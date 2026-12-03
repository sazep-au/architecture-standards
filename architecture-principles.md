# Architecture Principles for sazep-au

Status: DRAFT for owner review. Applies to every product in the organisation.
Read with the stack standards in this repo (`api-development`, `event-driven-lambda`, `lib-development`, `nextjs-development`) and the ADRs in each product repo.

Words: **MUST** = required. **SHOULD** = default; deviate only with a written reason. Anything marked **TO CONFIRM** is an assumption, not a fact about sazep-au.

---

## 1. Principles

### P1. We are AWS only
**Rule:** Every workload runs on AWS. No other cloud, and no third-party hosted runtime for production data, without an ADR.
**Why:** One bill, one security model, one skill set.
**How we check:** ADR required for any non-AWS runtime. Review of new dependencies on external SaaS.

### P2. Serverless first
**Rule:** Build with managed, pay-per-use services first: Lambda, API Gateway or AppSync, DynamoDB, S3, EventBridge, SQS/SNS, Step Functions, Cognito, CloudFront. Containers (ECS/Fargate) or EC2 MUST have an ADR that says why serverless does not fit.
**Why:** No idle cost, no servers to patch, scales to zero. This matches the AWS Serverless Lens.
**How we check:** PR review; an ADR link is required in the PR when the stack adds ECS, EKS, EC2, RDS or OpenSearch.
Note: Lambda packaged as a container image is still Lambda and is allowed (the event-driven standard uses it). Use `arm64`.

### P3. Always look for the cheapest option that meets the need
**Rule:** For every choice, pick the cheapest option that meets the requirement. Every design doc and every ADR MUST state (1) its cost, as a monthly estimate or the cost driver (per request, per GB, per hour), in non-prod and prod, and (2) the cheaper alternative that was considered and why it was not enough. Keep fixed-cost components (KMS keys, secrets, NAT gateways, provisioned capacity, always-on endpoints) near the minimum.
**Why:** Fixed-cost parts bill every month, even at zero traffic. About 40 products multiplies each one.
**How we check:** The ADR template and PR template have "Cost" and "Cheaper alternative considered" fields; review blocks without them. Cost-allocation tags (P11) and a monthly cost review per product. AWS Budgets alert on each account (TO CONFIRM: budget amounts).

### P3a. No customer-managed KMS keys by default
**Rule:** In every environment, including prod, use AWS-owned or AWS-managed keys. A customer-managed key (CMK) is allowed only with an ADR that names a requirement that cannot be met otherwise (for example compliance or cross-account sharing) and states its monthly cost.
**Why:** A CMK costs money each month plus per request, and adds a key policy on top of IAM.
**How we check:** CDK test fails if the synthesised stack has `AWS::KMS::Key` without an ADR reference (chimbuk already has this test, ADR-0004).

### P4. Paid optional services are switched by environment
**Rule:** Optional paid services are controlled by one typed config flag per environment. They are **OFF in non-prod and ON in prod**. When a flag is off, a cheaper alternative MUST be in place, and the code MUST work both ways.

| Capability | Prod (flag ON) | Non-prod (flag OFF) |
|---|---|---|
| Tracing | X-Ray active tracing | No tracing |
| Logs | Structured, `INFO`, retention per P8 | Structured, 1 to 7 day retention, `DEBUG` allowed |
| Metrics | Custom EMF metrics, dashboards | Built-in Lambda/API metrics only; no custom dashboards |
| Alarms | CloudWatch alarms to SNS | None (or one shared alarm per account) |
| Secrets | SSM Parameter Store `SecureString` by default; Secrets Manager only when rotation is needed | SSM Parameter Store (String or SecureString) |
| Encryption keys | AWS-owned or AWS-managed keys (see P3a). No CMK without an ADR | AWS-owned or AWS-managed keys. No CMK |
| NAT gateway | Only if a VPC Lambda needs the internet; prefer VPC endpoints or no VPC | None; do not put non-prod Lambdas in a VPC |
| DynamoDB PITR, backups | ON | OFF |
| WAF | ON for public endpoints (TO CONFIRM) | OFF |

**Why:** Prod needs insight and safety. Non-prod needs neither at that price.
**How we check:** Flags live in the shared template config (`@sazep/sazep-projen`, TO CONFIRM how it exposes them). A CDK snapshot test per product synthesises both modes and asserts the non-prod stack has no `AWS::KMS::Key`, no `AWS::SecretsManager::Secret` and no `AWS::EC2::NatGateway` unless allowed by ADR.

### P5. Infrastructure as code: CDK through the projen template only
**Rule:** All AWS resources are defined in AWS CDK (TypeScript). Every repo is generated and updated from `@sazep/sazep-projen`. No console changes, no hand-written CloudFormation, no Terraform. Stay within 2 minor versions of the current template.
**Why:** Same shape everywhere, so one fix reaches all products.
**How we check:** `projen` synth produces no diff in CI. A scheduled report lists repos behind the template version.

### P6. Security baseline
**Rule:**
- One IAM role per function, least privilege, no `*` actions or resources without a comment and review.
- No secrets in code, env files, logs or images. Read them from SSM or Secrets Manager at runtime (cached).
- Encryption at rest and in transit on by default: S3 SSE and TLS-only bucket policy, DynamoDB encryption, SQS managed encryption, HTTPS only.
- Validate every input at the edge (Zod, as in the stack standards).
- CloudTrail on in every account.
**Why:** Cheap to do at the start, costly to retrofit.
**How we check:** `cdk-nag` (AWS Solutions pack) in CI; secret scanning on push; IAM Access Analyzer (TO CONFIRM).

### P7. Event-driven by default
**Rule:** Services talk through events and queues (EventBridge, SQS, SNS, Streams). Use synchronous calls only when the caller needs the answer now. Every consumer is idempotent, uses a DLQ, and returns partial batch failures.
**Why:** Loose coupling, retries for free, and no paying for waiting.
**How we check:** Each queue has a DLQ and an alarm (prod). Idempotency per the event-driven standard. Review.

### P8. Observability baseline
**Rule:** All logs are structured JSON via `@sazep/sazep-logger`. Log identifiers, not payloads or PII. Log retention is set explicitly on every log group: **non-prod 7 days or less, prod 30 days or more** (TO CONFIRM exact prod value and any compliance need). Prod `LOG_LEVEL=INFO`. Correlation id on every request and event.
**Why:** Unset retention is forever, and log ingestion is a leading serverless cost.
**How we check:** CDK test asserts `RetentionInDays` on every log group. Aspect in the template applies the default.

### P9. Data
**Rule:**
- DynamoDB on-demand by default. Single-table design when access patterns are known and related; separate tables when they are not.
- No scans in request paths.
- S3: lifecycle rules on every bucket (expire temp data, move cold data to cheaper classes, abort incomplete uploads, expire old versions). Block public access.
- Production data stores: deletion protection and retain on delete. Non-prod: destroy on delete.
- Pick the Region once per product (TO CONFIRM: approved Region list; chimbuk ADRs mention Sydney).
**Why:** On-demand and lifecycle rules stop cost from growing by itself.
**How we check:** CDK assertions for lifecycle and removal policy; code review for access patterns.

### P10. CI/CD
**Rule:** Every code repo has a CI workflow (GitHub Actions) that runs lint, type-check, tests, projen synth check, `cdk synth` and `cdk-nag`. Merge to main deploys to non-prod automatically. Prod deploys from the same commit, by approval. Deploy with short-lived OIDC roles, never stored AWS keys. Container images are tagged by git SHA and pinned by digest.
**Why:** One path to prod, and the same artifact in each stage.
**How we check:** Branch protection requires CI. Template-provided workflow. Report of repos without CI.

### P11. Naming and tagging
**Rule:** Resource names: `<product>-<env>-<component>` (TO CONFIRM). Every resource carries tags applied at the stack level:
`Product`, `Environment` (`nonprod`/`prod`; finer value such as `dev`/`staging` allowed), `Owner`, `CostCenter` (TO CONFIRM), `DataClassification`.
Activate these as cost-allocation tags in billing.
**Why:** Without tags we cannot see which product costs what.
**How we check:** CDK Aspect adds tags; test asserts they exist. Monthly untagged-cost report.

### P12. Environments and accounts
**Rule:** Two classes: **non-prod** and **prod**. Prod lives in its own AWS account, separate from non-prod. Non-prod may hold several stages (for example `dev`, `staging`) in one account. Accounts are in one AWS Organization with SCPs (TO CONFIRM how sazep-au is set up today). Stages differ only by config, never by code branches.
**Why:** Account boundary is the strongest blast-radius limit, and it keeps prod costs and access clean.
**How we check:** Deploy roles scoped per account. Config schema has one file per environment.

### P13. Decisions are written down (ADRs)
**Rule:** Write an ADR with cost and cheaper alternative stated (template in Appendix A and `adr/0000-template.md`) when a change:
- adds a non-serverless runtime (container, EC2, RDS, OpenSearch) or any always-on cost;
- turns ON a paid optional service in non-prod, or adds a customer-managed KMS key (P3a), Secrets Manager secret or NAT gateway;
- adds a new AWS service to the org or a new cross-product contract;
- departs from a rule in this document or the stack standards;
- picks between options that are hard to undo (data model, auth model, event schema).
Each product family needs at least one ADR. ADRs are short (one page) and live in `docs/adr/` of the product repo.
**Why:** The next person can see why, and can tell when it no longer holds.
**How we check:** PR template question "Does this need an ADR?". Report of product families with no ADR.

---

## 2. Agreement with existing decisions

Read from `sazep-au/architecture-standards` and `sazep-au/chimbuk` (docs and 5 ADRs). Not read: other product repos.

| Existing item | Status vs these principles |
|---|---|
| chimbuk ADR-0004: AWS-managed keys, no customer-managed KMS; a jest test fails if one is added | Agrees with P3a/P4. Good model to copy into the template. |
| chimbuk: secrets as SSM `SecureString` (issue #149) | Agrees with P4. |
| chimbuk ADR-0002: Step Functions Standard + Lambda; managed harness not adopted (ADR-0005) | Agrees with P2 and P13 (decision recorded with review triggers). |
| chimbuk ADR-0001: `AWS_IAM` + SigV4 via BFF, no JWT authorizer | Not in conflict. Cognito stays the default for new user-facing APIs; this is a recorded exception. |
| chimbuk ADR-0003: REST API with Lambda response streaming | Agrees with P2. |
| Event-driven standard: "Enable X-Ray tracing on all functions" | **CONFLICT with P4.** Proposed change: tracing ON in prod, OFF in non-prod by flag. |
| Event-driven standard: Staging logs at `DEBUG` "mirror production" | **CONFLICT with P3/P4/P8 (cost).** Proposed: staging is non-prod; use `INFO` unless investigating, with short retention. |
| Event-driven standard: "Secrets Manager or Parameter Store" | **Narrow with P4.** Proposed: Parameter Store first. Secrets Manager needs a reason (rotation). |
| Event-driven standard: metrics via CloudWatch EMF | **Gate with P4.** Custom metrics ON in prod, OFF in non-prod. |
| Event-driven standard: Lambda container image on `nodejs:20`, `arm64`, ECR by digest | Agrees. Node 20 may be old: TO CONFIRM runtime policy. |
| Event-driven standard: DLQs, partial batch failure, idempotency, least-privilege role per function | Agrees with P6/P7. |
| API standard: DynamoDB, S3, SSM; `@sazep/sazep-logger` | Agrees with P8/P9. |

These conflicts must be settled by the owner before the stack standards are edited. This PR does not edit them.

---

## 3. Open questions for the owner

1. Which AWS Region(s) are approved, and is data residency (Australia) a rule? 
2. Is the account layout today one prod account plus one non-prod account per product, or shared across products? Is AWS Organizations with SCPs in place?
3. Should staging count as non-prod for flags (our proposal), or does it need prod-like tracing and alarms before release?
4. Prod log retention, backup (PITR) and WAF: are there compliance needs that set minimums?
5. Does `@sazep/sazep-projen` already have environment flags, tag Aspects and `cdk-nag`? If not, do we add them there first?
6. Do you accept changing the event-driven standard (X-Ray, staging DEBUG, Secrets Manager) as listed in section 2?

---

## Appendix A. ADR template

See `adr/0000-template.md` (same text).

Sections: Status, Date, Owner, Related, Context, Options, Decision, Cost, Cheaper alternative considered, Reasons, Consequences, Review triggers.
