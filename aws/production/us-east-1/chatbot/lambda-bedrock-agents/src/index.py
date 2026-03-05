import json
import os
import time
import uuid
import boto3
import datetime

# ---------- Config ----------
DEBUG = os.environ.get("DEBUG", "false").lower() == "true"
ENABLE_TRACE = os.environ.get("ENABLE_TRACE", "false").lower() == "true"

AGENT_ID = os.environ["BEDROCK_AGENT_ID"].strip()
ALIAS_ID = os.environ["BEDROCK_AGENT_ALIAS_ID"].strip()

# Optional S3 log sink (useful when you don't have CloudWatch access)
S3_LOG_BUCKET = os.environ.get("S3_LOG_BUCKET", "").strip()
S3_LOG_PREFIX = os.environ.get("S3_LOG_PREFIX", "logs/lambda-bedrock-agents/").strip()
MAX_S3_LOG_BYTES = int(os.environ.get("MAX_S3_LOG_BYTES", "524288"))  # 512 KB per invocation

# Clients
brt = boto3.client("bedrock-agent-runtime")
s3 = boto3.client("s3") if S3_LOG_BUCKET else None

# In-memory log buffer for S3 (JSON Lines)
_LOG_BUFFER = []
_LOG_BYTES = 0


def _mask(s: str, keep: int = 4) -> str:
    if not s:
        return ""
    s = s.strip()
    if len(s) <= keep:
        return s
    return f"{s[:keep]}***{s[-keep:]}"


def _log(level: str, msg: str, **kwargs):
    """
    Structured log (one line JSON).
    - Always prints (CloudWatch).
    - Optionally buffers logs and flushes to S3 at end of invocation.
    """
    payload = {
        "ts": datetime.datetime.utcnow().isoformat() + "Z",
        "level": level,
        "msg": msg,
        **kwargs,
    }
    line = json.dumps(payload, ensure_ascii=False)

    # CloudWatch (if enabled in account)
    print(line)

    # Buffer to S3 (if configured)
    global _LOG_BYTES
    if S3_LOG_BUCKET:
        b = (line + "\n").encode("utf-8")
        if _LOG_BYTES + len(b) <= MAX_S3_LOG_BYTES:
            _LOG_BUFFER.append(line)
            _LOG_BYTES += len(b)


def _flush_logs_to_s3(aws_request_id: str, session_id: str = "unknown"):
    """
    Flush buffered logs to S3 as JSON Lines.
    Never raises (logging must not break the function).
    """
    if not S3_LOG_BUCKET or not _LOG_BUFFER:
        return

    dt = datetime.datetime.utcnow()
    # Safe-ish session id for S3 key
    safe_session = "".join([c for c in (session_id or "unknown") if c.isalnum() or c in ("-", "_")])[:80]

    key = (
        f"{S3_LOG_PREFIX}"
        f"date={dt.strftime('%Y-%m-%d')}/"
        f"hour={dt.strftime('%H')}/"
        f"request_id={aws_request_id}_session={safe_session}.jsonl"
    )

    body = ("\n".join(_LOG_BUFFER) + "\n").encode("utf-8")

    try:
        s3.put_object(
            Bucket=S3_LOG_BUCKET,
            Key=key,
            Body=body,
            ContentType="application/json",
        )
    except Exception as e:
        # Don't fail the Lambda if S3 logging fails
        print(json.dumps(
            {
                "ts": datetime.datetime.utcnow().isoformat() + "Z",
                "level": "WARN",
                "msg": "Failed to write logs to S3",
                "error_type": e.__class__.__name__,
                "error": str(e),
                "bucket": S3_LOG_BUCKET,
                "key": key,
            },
            ensure_ascii=False
        ))


def _read_text(event: dict) -> tuple[str, str]:
    body = event.get("body")
    if body:
        try:
            payload = json.loads(body) if isinstance(body, str) else body
        except json.JSONDecodeError:
            payload = {}
    else:
        payload = {}

    qs = event.get("queryStringParameters") or {}
    text = (payload.get("text") or qs.get("text") or "").strip()
    session_id = (payload.get("sessionId") or qs.get("sessionId") or "").strip()

    if not session_id:
        session_id = f"test-{uuid.uuid4().hex}"

    return text, session_id


def _invoke_agent(text: str, session_id: str, aws_request_id: str) -> str:
    start = time.time()

    _log(
        "INFO",
        "Invoking Bedrock agent",
        aws_request_id=aws_request_id,
        region=brt.meta.region_name,
        agent_id=_mask(AGENT_ID),
        alias_id=_mask(ALIAS_ID),
        session_id=session_id,
        input_len=len(text),
        enable_trace=ENABLE_TRACE,
    )

    resp = brt.invoke_agent(
        agentId=AGENT_ID,
        agentAliasId=ALIAS_ID,
        sessionId=session_id,
        inputText=text,
        enableTrace=ENABLE_TRACE,
    )

    out_parts = []
    chunk_count = 0
    trace_count = 0

    # Stream events
    for ev in resp.get("completion", []):
        # Trace events
        if "trace" in ev:
            trace_count += 1
            if DEBUG:
                trace_str = json.dumps(ev["trace"], ensure_ascii=False)
                _log("DEBUG", "Bedrock trace event", aws_request_id=aws_request_id, trace=trace_str[:8000])

        # Text chunks
        chunk = ev.get("chunk")
        if chunk and "bytes" in chunk:
            chunk_count += 1
            out_parts.append(chunk["bytes"].decode("utf-8", errors="replace"))

    answer = "".join(out_parts).strip()
    elapsed_ms = int((time.time() - start) * 1000)

    _log(
        "INFO",
        "Bedrock agent completed",
        aws_request_id=aws_request_id,
        session_id=session_id,
        elapsed_ms=elapsed_ms,
        chunk_count=chunk_count,
        trace_count=trace_count,
        answer_len=len(answer),
    )

    if DEBUG:
        _log("DEBUG", "Answer preview", aws_request_id=aws_request_id, preview=answer[:1200])

    return answer


def lambda_handler(event, context):
    aws_request_id = getattr(context, "aws_request_id", "unknown")
    session_id_for_logs = "unknown"

    try:
        # Basic request logging
        if DEBUG:
            _log(
                "DEBUG",
                "Incoming event",
                aws_request_id=aws_request_id,
                event=json.dumps(event, ensure_ascii=False)[:8000],
            )
        else:
            _log(
                "INFO",
                "Incoming request",
                aws_request_id=aws_request_id,
                has_body=bool(event.get("body")),
                has_qs=bool(event.get("queryStringParameters")),
                source=event.get("requestContext", {}).get("http", {}).get("sourceIp"),
                path=event.get("rawPath"),
                method=event.get("requestContext", {}).get("http", {}).get("method"),
            )

        text, session_id = _read_text(event)
        session_id_for_logs = session_id

        if not text:
            _log("WARN", "Missing text in request", aws_request_id=aws_request_id, session_id=session_id)
            return {
                "statusCode": 400,
                "headers": {"Content-Type": "application/json"},
                "body": json.dumps({"error": "Missing 'text' in request"}, ensure_ascii=False),
            }

        answer = _invoke_agent(text, session_id, aws_request_id)

        return {
            "statusCode": 200,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({"sessionId": session_id, "answer": answer}, ensure_ascii=False),
        }

    except Exception as e:
        _log(
            "ERROR",
            "Lambda failed",
            aws_request_id=aws_request_id,
            error_type=e.__class__.__name__,
            error=str(e),
            region=brt.meta.region_name,
            agent_id=_mask(AGENT_ID),
            alias_id=_mask(ALIAS_ID),
        )
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({"error": f"{e.__class__.__name__}: {str(e)}"}, ensure_ascii=False),
        }

    finally:
        _flush_logs_to_s3(aws_request_id, session_id_for_logs)