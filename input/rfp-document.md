# Request for Proposal
## Cloud Infrastructure Modernization and Managed Services
**RFP Number**: GOV-2026-CLOUD-047
**Issuing Agency**: Department of Technology Services, State of Exemplar
**Issue Date**: March 15, 2026
**Submission Deadline**: April 15, 2026, 5:00 PM EST
**Contact**: procurement@exemplar.state.gov

---

## Section 1: Introduction and Background

The Department of Technology Services (DTS), State of Exemplar, is seeking qualified vendors
to provide cloud infrastructure modernization services and ongoing managed services for a
portfolio of 18 legacy applications currently running on-premises.

DTS operates critical services for 3 million residents including driver licensing, tax processing,
and benefits administration. The current on-premises infrastructure is approaching end-of-life,
and DTS requires a modern, secure, scalable cloud platform.

**Estimated Contract Value**: $3.5M over 24 months
**Contract Type**: Firm-Fixed-Price for Phase 1; Time-and-Materials NTE for Phase 2; Monthly
Recurring for Phase 3.

---

## Section 2: Scope of Work

### 2.1 Cloud Assessment and Strategy (Phase 1)

**REQ-001** [Mandatory] The vendor shall conduct a comprehensive discovery and assessment of
all 18 legacy applications, documenting dependencies, data flows, and regulatory constraints.
*Response Format: Narrative, max 1,500 words*
*Evaluation Weight: High*

**REQ-002** [Mandatory] The vendor shall deliver a Cloud Migration Roadmap prioritizing
workloads by business criticality, migration complexity, and regulatory requirements.
*Response Format: Narrative + Table showing prioritized workload list*
*Evaluation Weight: High*

**REQ-003** [Optional] The vendor should provide a Total Cost of Ownership (TCO) analysis
comparing on-premises costs to projected cloud costs over 5 years.
*Response Format: Table*
*Evaluation Weight: Medium*

### 2.2 Cloud Migration (Phase 2)

**REQ-004** [Mandatory] The vendor shall migrate all 18 applications to AWS GovCloud (US)
with zero data loss and no more than 4 hours of planned downtime per application.
*Response Format: Narrative describing migration approach*
*Evaluation Weight: High*

**REQ-005** [Mandatory] The vendor shall implement Infrastructure as Code (IaC) for all
migrated workloads using Terraform or AWS CloudFormation.
*Response Format: Yes/No + brief description of approach*
*Evaluation Weight: Medium*

**REQ-006** [Mandatory] The vendor shall conduct parallel-run validation for each workload
for a minimum of 10 business days prior to production cutover.
*Response Format: Narrative*
*Evaluation Weight: High*

**REQ-007** [Desirable] The vendor should implement automated cost optimization controls
including right-sizing recommendations and scheduled scaling.
*Response Format: Narrative*
*Evaluation Weight: Low*

### 2.3 Security and Compliance

**REQ-008** [Mandatory] The vendor shall ensure all migrated workloads comply with NIST
SP 800-53 Rev 5 (Moderate baseline) controls.
*Response Format: Narrative + compliance checklist table*
*Evaluation Weight: High*

**REQ-009** [Mandatory] The vendor shall implement encryption at rest and in transit for
all data, using FIPS 140-2 validated cryptographic modules.
*Response Format: Narrative*
*Evaluation Weight: High*

**REQ-010** [Mandatory] The vendor shall provide evidence of current SOC 2 Type II
certification covering services described in this proposal.
*Response Format: Yes/No + certification details*
*Evaluation Weight: High*

**REQ-011** [Mandatory] The vendor shall conduct a penetration test of the migrated
environment within 30 days of Phase 2 completion and remediate all Critical and High findings.
*Response Format: Narrative*
*Evaluation Weight: Medium*

**REQ-012** [Optional] The vendor should have experience supporting FedRAMP authorization.
*Response Format: Reference list*
*Evaluation Weight: Medium*

### 2.4 Managed Services (Phase 3)

**REQ-013** [Mandatory] The vendor shall provide 24/7 infrastructure monitoring with
automated alerting and a documented incident response process.
*Response Format: Narrative*
*Evaluation Weight: High*

**REQ-014** [Mandatory] The vendor shall guarantee 99.9% uptime SLA for Tier 1 applications
with P1 incident response time of 15 minutes or less.
*Response Format: Yes/No + SLA table*
*Evaluation Weight: High*

**REQ-015** [Mandatory] The vendor shall provide monthly performance and cost reports
delivered to DTS by the 5th business day of each month.
*Response Format: Narrative describing reporting approach*
*Evaluation Weight: Medium*

---

## Section 3: Technical Requirements

**REQ-016** [Mandatory] The vendor must have a minimum of 5 AWS GovCloud deployments
in the past 3 years. Provide client references.
*Response Format: Reference table (client, scope, year, contact)*
*Evaluation Weight: High*

**REQ-017** [Mandatory] The vendor shall assign a dedicated Project Manager (PMP certified)
for the duration of the contract.
*Response Format: Yes/No + proposed PM's resume/bio*
*Evaluation Weight: Medium*

**REQ-018** [Mandatory] The vendor shall assign a dedicated Security Architect (CISSP or
equivalent) for Phase 1 and Phase 2.
*Response Format: Yes/No + proposed Security Architect's resume/bio*
*Evaluation Weight: Medium*

---

## Section 4: Proposal Format Requirements

Proposals must include:
1. Executive Summary (max 500 words)
2. Technical Approach (organized by Section 2 subsections)
3. Past Performance (minimum 3 references, table format)
4. Key Personnel (resumes for PM and Security Architect required)
5. Pricing (separate sealed section)
6. Compliance Matrix (required)

**Page Limit**: 40 pages maximum (excluding appendices and pricing)
**File Format**: PDF preferred; Microsoft Word acceptable

---

## Section 5: Evaluation Criteria

| Criterion | Weight |
|---|---|
| Technical Approach | 40% |
| Past Performance | 25% |
| Key Personnel | 20% |
| Price | 15% |

Proposals will be evaluated on a best-value basis.
