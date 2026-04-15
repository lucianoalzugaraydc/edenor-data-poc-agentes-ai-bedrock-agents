README.md
# AI Knowledge Agent Platform

## Overview

This project implements an **AI-powered knowledge assistant platform** built on AWS.  
The solution enables users to query a knowledge base of documents using natural language through a conversational interface powered by **Amazon Bedrock Agents**.

Documents are stored in Amazon S3, automatically processed into vector embeddings, and indexed using **S3 Vectors**. The agent uses these embeddings to retrieve relevant context and generate responses using a foundation model.

The platform is designed with **Infrastructure as Code (IaC)** and can be deployed entirely through Terraform/Terragrunt.

Key capabilities include:

- Natural language question answering over internal documents
- Automatic document ingestion and vector indexing
- Retrieval-Augmented Generation (RAG)
- Fully automated infrastructure deployment
- Scalable serverless architecture

---

# Architecture

## Architecture Diagram

> _(Insert architecture diagram here)_


![ Architecture diagram ](assets/architecture.png)


The solution architecture is composed of the following core components:

- **Amazon S3**
  - Stores source documents for the knowledge base
  - Stores frontend assets
- **Amazon S3 Vectors**
  - Stores vector embeddings generated from the documents
- **Amazon Bedrock Knowledge Base**
  - Manages document ingestion and retrieval
- **Amazon Bedrock Agent**
  - Handles reasoning and orchestration
  - Uses a foundation model to generate responses
- **AWS Lambda**
  - Backend service that invokes the Bedrock Agent
- **Amazon API Gateway**
  - Exposes the backend via HTTP APIs
- **Terraform / Terragrunt**
  - Infrastructure provisioning and orchestration

---

# Project Structure
```

├── aws
│   ├── production
│   │   ├── environment.hcl
│   │   └── us-east-1
│   │       ├── bootstrap             -- Files for pre deployment
│   │       ├── chatbot-security      -- [Security team] IAM roles and policies
│   │       │   ├── iam-bedrock-agent     -- IAM role for Bedrock Agent
│   │       │   ├── iam-knowledge-base    -- IAM role for Bedrock Knowledge Base
│   │       │   └── iam-lambda            -- IAM role for Lambda function
│   │       └── chatbot               -- [Infra team] Compute and data resources
│   │           ├── api-gateway           -- APIGW Unit
│   │           ├── bedrock-agent         -- Bedrock agent Unit
│   │           ├── knowledge-base        -- Knowledge Bases for Bedrock Unit
│   │           ├── lambda-bedrock-agents -- Lambda unit for call the agent
│   │           ├── s3-assets             -- S3 Unit for assets like lambda zips
│   │           ├── s3-data               -- S3 Unit for kb source
│   │           └── s3-vectors            -- S3 Unit for kb vector store
│   └── root.hcl
├── modules
│   ├── api-gateway
│   ├── bedrock-agent
│   ├── bedrock-knowledge-base
│   ├── generic-lambda
│   ├── iam-bedrock-agent
│   ├── iam-bedrock-knowledge-base
│   ├── iam-lambda-bedrock
│   ├── s3-bucket
│   ├── s3-vectors
│   └── tf-backend
├── README.md
└── requirements.txt
```

### Description

| Component | Purpose |
|--------|--------|
| bootstrap | Terraform backend configuration |
| s3-assets | Static asset storage |
| s3-data | Knowledge base document storage |
| s3-vectors | Vector embedding storage |
| knowledge-base | Bedrock Knowledge Base configuration |
| bedrock-agent | Bedrock Agent configuration |
| lambda-bedrock-agents | Backend service invoking the agent |
| api-gateway | Public API endpoint |

---

# Technical Stack

### Cloud Platform

- AWS

### Core AI Services

- Amazon Bedrock
- Bedrock Agents
- Bedrock Knowledge Base

### Vector Storage

- Amazon S3 Vectors

### Compute

- AWS Lambda

### API Layer

- Amazon API Gateway

### Storage

- Amazon S3

### Infrastructure

- Terraform
- Terragrunt

---

# Key Architecture Decisions

## Serverless-first design

The platform uses serverless services wherever possible to minimize operational overhead and provide automatic scaling.

Services used:

- Lambda
- API Gateway
- S3
- Bedrock

---

## Retrieval-Augmented Generation (RAG)

Instead of training a custom model, the system uses **retrieval augmentation**:

1. Documents are stored in S3
2. Bedrock converts them to embeddings
3. Embeddings are stored in S3 Vectors
4. Queries retrieve relevant chunks
5. A foundation model generates the response

---

## S3 Vectors for vector storage

Instead of OpenSearch or a self-managed vector database, the architecture uses **S3 Vectors**, which provides:

- native integration with Bedrock
- serverless scalability
- lower operational overhead

---

## Infrastructure as Code

The entire platform is deployed via:

- Terraform modules
- Terragrunt environments

Benefits:

- reproducibility
- environment isolation
- version control of infrastructure

---

# Installation

## Prerequisites

The following tools must be installed:

- Terraform >= 1.6
- Terragrunt >= 0.55
- AWS CLI >= v2
- Python >= 3.11

AWS credentials must be configured locally:


aws configure


or via SSO:


aws configure sso


---

# Deployment

To deploy the entire infrastructure:


terragrunt run --all apply


This will deploy the following components in order:

1. Terraform backend
2. Storage buckets
3. Vector storage
4. Knowledge base
5. Bedrock agent
6. Lambda backend
7. API Gateway

Deployment typically takes **3–6 minutes**.

---

# Destroy Infrastructure

To destroy the infrastructure:


terragrunt run --all destroy


Note:

Destroying the infrastructure will remove:

- vector indexes
- knowledge base
- API endpoints
- S3 buckets

Ensure that no critical documents remain in the buckets.

---

# Uploading Documents

Documents must be uploaded to the **data bucket**:


s3-data bucket


Example:


aws s3 cp document.pdf s3://${data-bucket}/kb/


After uploading, run a **Knowledge Base Sync** from the AWS console or via API.

The ingestion process will:

1. Chunk documents
2. Generate embeddings
3. Store vectors in S3 Vectors

---

# API Usage

Once deployed, the API Gateway endpoint exposes the conversational interface.

Example request:


POST /chat


Example payload:


{
"message": "What does the system architecture look like?"
}


The backend Lambda will:

1. Send the query to the Bedrock Agent
2. Retrieve relevant documents
3. Generate a response using the foundation model

---

# Environment Variables

The Lambda function requires the following environment variables:

| Variable | Description |
|--------|--------|
| BEDROCK_AGENT_ID | Bedrock Agent identifier |
| BEDROCK_AGENT_ALIAS_ID | Agent alias identifier |
| DEBUG | Enables verbose logging |
| ENABLE_TRACE | Enables Bedrock trace debugging |
| S3_LOG_BUCKET | Optional log storage bucket |
| S3_LOG_PREFIX | Prefix for stored logs |

---

# Cost Considerations

The primary cost drivers for this architecture are:

- Bedrock model inference
- Bedrock Knowledge Base ingestion
- S3 Vectors storage
- Lambda invocations
- API Gateway requests

A cost estimation can be calculated using the AWS Pricing Calculator:


[ AWS Pricing Calculator ](/assets/cost-estimation.pdf)

## Cost Estimation Assumptions

The cost estimation for this project has been calculated using the AWS Pricing Calculator based on a **conservative and relatively high workload scenario**. The objective of this estimation is to avoid underestimating infrastructure costs and to provide a realistic upper bound for the expected usage.

The following assumptions were used for the estimation:

### Model Inference Load

- Model: Amazon Nova Pro
- Average requests: **1 request per minute**
- Active usage window: **4 hours per day**
- Estimated requests per day: **~240**
- Average input tokens per request: **300**
- Average output tokens per request: **10,000**

The output token estimate is intentionally high in order to simulate worst-case scenarios where the agent generates long, detailed responses.

### Embeddings Generation

The ingestion pipeline assumes a significant amount of content processing:

- **10,000 documents per month**
- **50,000 tokens per document**

This represents approximately **500 million tokens processed monthly for embeddings**, which simulates a large document ingestion workload.

### Vector Storage

The vector store estimation assumes:

- **1 vector index**
- **1,000,000 vectors**
- **1024 embedding dimensions**

This size is significantly larger than a typical proof-of-concept dataset, ensuring that the cost estimation remains conservative even if the knowledge base grows substantially.

### Lambda Execution

The backend service estimation assumes:

- **240 requests per day**
- **Average execution duration of 10 seconds**
- **512 MB of memory**

This workload covers the full flow of agent invocation, retrieval operations, and response generation.

### Storage

The estimation also assumes **100 GB of S3 storage**, which includes:

- source documents
- ingestion artifacts
- auxiliary assets

---

### Important Note

These assumptions represent a **heavy usage scenario for a proof-of-concept environment**.  
Actual costs during testing phases are expected to be **significantly lower**, particularly if:

- fewer documents are ingested
- response sizes are shorter
- the system receives fewer queries

The cost model therefore represents a **conservative upper-bound estimate rather than expected baseline usage**.

---

# Observability

Logs and monitoring are available via:

- CloudWatch Logs (Lambda execution)
- API Gateway access logs
- Bedrock Agent trace logs (if enabled)

Optional log export to S3 can be enabled via environment variables.

---

# Security

Security best practices implemented:

- IAM roles with least privilege
- Server-side encryption for S3
- No public S3 buckets
- API access controlled via IAM or gateway configuration

## Documentacion especifica de seguridad

All IAM roles, trust policies, and permission scopes for this solution are documented and managed in a dedicated folder owned by the Security team:

[aws/production/us-east-1/chatbot-security/README.md](aws/production/us-east-1/chatbot-security/README.md)

That document covers:

- IAM role definitions per service (Knowledge Base, Bedrock Agent, Lambda)
- Trust policy conditions and scope
- Permission boundaries and ARN construction strategy
- Deployment instructions for the Security team

---

# Future Improvements

Potential enhancements include:

- Improve stage deployment
- Centralize configuration
- Add unit testing

---

# Troubleshooting

## Knowledge Base Sync Errors

Common causes:

- metadata exceeding size limits
- unsupported document formats
- ingestion failures

Verify document structure and metadata size.

---

## Agent Invocation Errors

Ensure the Lambda environment variables contain valid:


- BEDROCK_AGENT_ID
- BEDROCK_AGENT_ALIAS_ID

---