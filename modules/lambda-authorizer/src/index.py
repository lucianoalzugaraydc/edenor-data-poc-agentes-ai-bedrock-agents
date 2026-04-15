import os
import boto3
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ssm = boto3.client("ssm")
PARAMETER_NAME = os.environ["AUTH_TOKEN_PARAMETER"]


def lambda_handler(event, context):
    """
    Lambda authorizer for API Gateway HTTP API (payload format 2.0).
    Uses simple response format: returns {"isAuthorized": bool}.

    The Authorization header value is passed by API Gateway as the first
    element of the identitySource list (identity source: $request.header.Authorization).
    Accepts both raw tokens and "Bearer <token>" format.
    """
    identity_sources = event.get("identitySource", [])
    raw_token = identity_sources[0].strip() if identity_sources else ""

    if raw_token.lower().startswith("bearer "):
        raw_token = raw_token[7:].strip()

    try:
        response = ssm.get_parameter(Name=PARAMETER_NAME, WithDecryption=True)
        expected = response["Parameter"]["Value"].strip()
        is_authorized = bool(raw_token) and (raw_token == expected)
    except Exception as e:
        logger.error(f"Error fetching SSM parameter: {e}")
        is_authorized = False

    logger.info(f"Authorization result: {is_authorized}")
    return {"isAuthorized": is_authorized}
