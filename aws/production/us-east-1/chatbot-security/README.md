# chatbot-security — Security Team Deployment

This folder contains all **IAM resources** for the Edenor chatbot platform. It is owned and deployed exclusively by the **Security team**.

No compute resources (Lambda, API Gateway, Bedrock services, S3 buckets) are defined here. This folder is the single source of truth for every IAM role and policy in the chatbot solution.

---

## Ownership

| Team | Responsibility |
|---|---|
| **Security** | This folder (`chatbot-security/`) — IAM roles, trust policies, permission boundaries |
| **Infrastructure** | `chatbot/` folder — S3, Lambda, Bedrock Agent, API Gateway |

---

## Units

### `iam-knowledge-base/`

**IAM role for Amazon Bedrock Knowledge Base.**

- Trust policy: `bedrock.amazonaws.com`
- Permissions:
  - `s3:GetObject`, `s3:ListBucket` → source documents bucket (`{name_prefix}-data`)
  - `bedrock:InvokeModel` → embedding model (Amazon Titan Embed Text v2)
  - `s3vectors:*` (GetVectors, QueryVectors, PutVectors, DeleteVectors, GetIndex, ListIndexes, GetVectorBucket, ListVectorBuckets) → vector bucket and index
- Module: `modules/iam-bedrock-knowledge-base`

---

### `iam-bedrock-agent/`

**IAM execution role for the Bedrock Agent.**

- Trust policy: `bedrock.amazonaws.com` with `aws:SourceAccount` and `AWS:SourceArn` conditions (scoped to agents in this account only)
- Permissions:
  - `bedrock:InvokeModel` → Claude 3.5 Sonnet foundation model
- Optional: extra inline policy via `inline_policy_json` input (e.g., for action groups or guardrails)
- Module: `modules/iam-bedrock-agent`

---

### `iam-lambda/`

**IAM execution role for the backend Lambda function.**

- Trust policy: `lambda.amazonaws.com`
- Managed policies attached:
  - `AWSLambdaBasicExecutionRole` (CloudWatch Logs write access)
- Inline permissions:
  - `bedrock:Retrieve`, `bedrock:RetrieveAndGenerate` → all Knowledge Bases in this account/region
  - `bedrock:InvokeModel`, `bedrock:InvokeModelWithResponseStream` → all foundation models in this account/region
  - `s3:PutObject`, `s3:PutObjectAcl` → `{name_prefix}-assets/logs/lambda-bedrock-agents/*`
  - `s3:GetBucketLocation` → `{name_prefix}-assets`
- Module: `modules/iam-lambda-bedrock`

> **Note on KB wildcard:** The Bedrock Knowledge Base ID is a UUID assigned by AWS at creation time and cannot be predicted before deployment. The Bedrock permissions are therefore scoped to `arn:aws:bedrock:{region}:{account_id}:knowledge-base/*`, which is restricted to this specific AWS account and region.

---

### `iam-lambda-authorizer/`

**IAM execution role for the API Gateway Lambda authorizer.**

> **Estado actual:** la unidad **se despliega normalmente** (rol IAM + Lambda + parametro SSM), pero el **API Gateway todavia no la usa**. El cableado en `modules/api-gateway/` y en `chatbot/api-gateway/terragrunt.hcl` esta comentado a la espera de que infra confirme el uso del authorizer (p. ej. flujo via Microsoft Teams). Para activarlo: descomentar los bloques marcados como `DISABLED` en esos archivos y volver a aplicar `chatbot/api-gateway`.

The authorizer Lambda validates the `Authorization` header on every `POST /chat` request by comparing the bearer token against a value stored in SSM Parameter Store. This unit owns only the IAM role; the Lambda function and SSM parameter are deployed by the infra team under `chatbot/lambda-authorizer/`.

- Trust policy: `lambda.amazonaws.com`
- Managed policies attached:
  - `AWSLambdaBasicExecutionRole` (CloudWatch Logs write access)
- Inline permissions:
  - `ssm:GetParameter` → `arn:aws:ssm:{region}:{account_id}:parameter/{name_prefix}/chatbot/api-auth-token`
- Module: `modules/iam-lambda-authorizer`

> **SSM parameter ARN determinism:** The parameter path `/{name_prefix}/chatbot/api-auth-token` is agreed upon between the Security and Infra teams and is fixed at design time. This allows the IAM policy to reference it by full ARN with no dependency on the `chatbot/` deployment.

---

## ARN Construction Strategy

All resource ARNs used in IAM policies are derived deterministically from `name_prefix`, `region`, and `account_id` — all available in `root.hcl`. This means **this folder has zero runtime dependencies on the `chatbot/` infra units** and can be deployed at any time.

| Resource | ARN pattern |
|---|---|
| S3 data bucket | `arn:aws:s3:::{name_prefix}-data` |
| S3 assets bucket | `arn:aws:s3:::{name_prefix}-assets` |
| S3 Vectors bucket | `arn:aws:s3vectors:{region}:{account_id}:vector-bucket/{name_prefix}-vectors` |
| S3 Vectors index | `arn:aws:s3vectors:{region}:{account_id}:index/{name_prefix}-vectors/{name_prefix}-vectors-index` |
| Bedrock KB (wildcard) | `arn:aws:bedrock:{region}:{account_id}:knowledge-base/*` |
| Foundation model | `arn:aws:bedrock:{region}::foundation-model/anthropic.claude-sonnet-4-5-20250929-v1:0` |
| SSM auth token | `arn:aws:ssm:{region}:{account_id}:parameter/{name_prefix}/chatbot/api-auth-token` |

---

## Deployment

The Security team deploys this folder independently. No prior infra deployment is required.

```bash
cd aws/production/us-east-1/chatbot-security
terragrunt run-all apply
```

Terragrunt deploys the four units in parallel (no inter-dependencies between them).

To plan without applying:

```bash
terragrunt run-all plan
```

---

## Relationship with `chatbot/` (Infra)

The IAM role ARNs produced by this folder are consumed by the infra units via Terragrunt `dependency` blocks:

| Security output | Consumed by (chatbot/) |
|---|---|
| `iam-knowledge-base` → `role_arn` | `knowledge-base/terragrunt.hcl` |
| `iam-bedrock-agent` → `role_arn` | `bedrock-agent/terragrunt.hcl` |
| `iam-lambda` → `role_arn` | `lambda-bedrock-agents/terragrunt.hcl` |
| `iam-lambda-authorizer` → `role_arn` | `lambda-authorizer/terragrunt.hcl` |

The infra team **must not modify** these roles directly. Any permission change must go through this folder and be reviewed by the Security team.

---

## Recommended Deployment Order

```
1. Security team:   cd chatbot-security && terragrunt run-all apply
2. Infra team:      cd chatbot          && terragrunt run-all apply
```

If infra needs to be destroyed and redeployed, the Security team roles do not need to be recreated (they are stable and independent).
