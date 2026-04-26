# Session Plan — Data Cloud Demo + SF CLI/Git Workflow
# User: Jawaharlal Jeyapandian (JJ)
# Date: 2026-04-25
# Org: orgfarm-e6d254f185-dev-ed.develop.lightning.force.com
# Username: epic.21501776528486287@orgfarm.salesforce.com

---

## CURRENT STATUS

### Data Cloud
- [x] CustomerProfiles Data Stream created (File Upload, customers.csv)
- [x] Email set as Primary Key
- [x] Data Stream deployed
- [ ] Field Mapping — IN PROGRESS (mapping page open, Select Objects not yet clicked)
- [ ] Identity Resolution
- [ ] Segment
- [ ] Activation

### Playwright MCP
- [x] Installed: node C:\Users\rohit\AppData\Roaming\npm\node_modules\@playwright\mcp\cli.js
- [x] Config: ~/.claude/settings.json + TestProjApr18/.mcp.json
- [x] Browser: --browser chrome (switched from chromium)
- [x] Permissions: all playwright tools allowed without popup
- [ ] VSCode reload needed to activate Chrome browser

### AWS
- Account: JJ Practice (494567492095)
- Status: Account created, needs S3 bucket setup
- Purpose: S3 Data Stream connector in Data Cloud

### SF CLI + Git
- [ ] git init on TestProjApr18
- [ ] GitHub repo creation
- [ ] Feature branch workflow

---

## PENDING TASKS — IN ORDER

### Track 1: Data Cloud Demo

#### Step 1: Field Mapping (NEXT)
- Open CustomerProfiles Data Stream → Start → Mappings page
- Click "Select Objects" in right panel
- Add: Individual, Contact Point Email, Contact Point Phone
- Map fields:
  - Individual ← FirstName, LastName, DateOfBirth, City, State, LoyaltyTier
  - Contact Point Email ← Email
  - Contact Point Phone ← Phone
- Click Save & Close

#### Step 2: Second DLO (Transformation concept)
- Show how to chain DLOs for data transformation
- Example: Split FullName → FirstName + LastName
- Explain: Raw DLO → Transformed DLO → DMO mapping

#### Step 3: Identity Resolution
- Navigate: Data Cloud → Identity Resolutions → New
- Name: CustomerProfiles_IR
- Match Rules:
  - Rule 1: Email — Exact Match
  - Rule 2: Phone — Exact Match (normalized)
  - Rule set: Email OR Phone (either match = same person)
- Reconciliation Rules:
  - Name fields: Most Frequent
  - DateOfBirth: Non-null (fill missing values)
  - City/State: Most Recent
  - LoyaltyTier: Source Priority (CRM wins)
- Deploy → Run Now
- Expected result: 10 rows → 5 unified golden profiles

#### Step 4: Segment
- Navigate: Data Cloud → Segments → New
- Source: Unified Individual
- Name: High_Value_Customers
- Filter: LoyaltyTier = Gold OR LoyaltyTier = Platinum
- Secondary filter: State = ON (Ontario)
- Publish segment
- Expected: 3-4 customers match

#### Step 5: S3 Data Stream (Additional connector demo)
- AWS Account: JJ Practice (494567492095)
- Create S3 bucket: jj-datacloud-demo
- Upload customers.csv to bucket
- Create IAM user with S3 read permissions
- Generate Access Key + Secret
- In Data Cloud: New Data Stream → Amazon S3 → configure connector

#### Step 6: Activation
- Navigate: Data Cloud → Activations → New
- Target: Salesforce CRM (Contact object)
- Source segment: High_Value_Customers
- Field mapping:
  - FirstName → Contact.FirstName
  - LastName → Contact.LastName
  - Email → Contact.Email
  - Phone → Contact.Phone
- Schedule: Real-time or daily batch
- Activate → verify Contacts created in CRM

---

### Track 2: SF CLI + Git Workflow

#### Step 1: Initialize Git
```bash
cd C:\Users\rohit\Documents\TestProjApr18
git init
git config user.name "Jawaharlal Jeyapandian"
git config user.email "jawaharlal2k@gmail.com"
```

#### Step 2: Create GitHub Repo
- Create repo on GitHub: TestProjApr18
- Connect remote:
```bash
git remote add origin https://github.com/<username>/TestProjApr18.git
```

#### Step 3: Initial Commit
```bash
git add .
git commit -m "Initial commit: Salesforce project with Data Cloud config"
git push -u origin main
```

#### Step 4: Feature Branch Workflow
```bash
git checkout -b feature/data-cloud-identity-resolution
# make changes
git add .
git commit -m "Add Identity Resolution ruleset for CustomerProfiles"
git push origin feature/data-cloud-identity-resolution
```

#### Step 5: Validate Before Deploy
```bash
sf project deploy validate --source-dir force-app --target-org orgfarm --test-level RunLocalTests
```

#### Step 6: Deploy to Org
```bash
sf project deploy start --source-dir force-app --target-org orgfarm
```

#### Step 7: Tag Release
```bash
git tag -a v1.0 -m "Data Cloud Phase 1: CustomerProfiles + Identity Resolution"
git push origin v1.0
```

#### Step 8: Simulate Rollback
```bash
git revert HEAD
git push origin main
sf project deploy start --source-dir force-app --target-org orgfarm
```

---

## KEY CONCEPTS TO EXPLAIN DURING DEMO

### Data Cloud Concepts
- DLO (Data Lake Object): raw landing zone for ingested data
- DMO (Data Model Object): standardized schema (Individual, ContactPointEmail, etc.)
- Multiple DLOs: chain for transformation before mapping to DMO
- Identity Resolution: match rules + reconciliation = golden record
- Matching rules: Exact / Fuzzy / Normalized
- Reconciliation: Most Recent / Most Frequent / Source Priority / Non-null
- Segment: filter on unified profiles
- Activation: push segment to target system

### Ingestion API (conceptual — not in Developer Edition)
- Real-time push vs S3 batch pull
- OAuth 2.0 Client Credentials flow
- POST to /api/v1/ingest/sources/{name}/{object}
- Use case at Sunlife: policy updates, claim events, website interactions

### Deployment Tools
- SF CLI: foundation for all deployments
- Git: audit trail + version control
- Copado: enterprise pipeline on top of SF CLI + Git
- Gearset: SaaS comparison + deployment tool (I can drive via Playwright)
- Claude Code role: developer side (write, fix, commit) — they handle ops side

---

## ENVIRONMENT DETAILS

### Salesforce Orgs
- vscodeOrg: sunlife-7a-dev-ed.develop.lightning.force.com (main dev org)
- orgfarm: orgfarm-e6d254f185-dev-ed.develop.lightning.force.com (Data Cloud org)

### Tools Configured
- SF CLI: authenticated to orgfarm
- Playwright MCP: chrome browser, all permissions allowed
- AWS: account JJ Practice (494567492095) — needs S3 setup
- Node.js: v22.13.1
- npm: 10.9.2

### Key Files
- customers.csv: C:\Users\rohit\DataCloudDemo\customers.csv
- MCP config: C:\Users\rohit\.claude\settings.json
- Project MCP: C:\Users\rohit\Documents\TestProjApr18\.mcp.json
