# RFP Response Automation — Plan

## Overview

Automated RFP response pipeline that parses incoming RFP requirement documents, matches company capabilities against each requirement, drafts section-by-section responses from a knowledge base of past proposals, reviews for compliance and completeness, and assembles the final response document with executive summary, appendices, and pricing framework.

## Agents (5)

| Agent | Model | Role |
|---|---|---|
| **rfp-parser** | claude-haiku-4-5 | Fast extraction — reads RFP documents, identifies sections, extracts individual requirements with metadata (mandatory/optional, evaluation weight, response format) |
| **capability-matcher** | claude-sonnet-4-6 | Deep matching — maps each requirement to company capabilities from knowledge base, identifies gaps, scores coverage confidence |
| **response-drafter** | claude-sonnet-4-6 | Content generation — drafts section-by-section responses drawing from past proposals and capability descriptions |
| **compliance-reviewer** | claude-sonnet-4-6 | Quality gate — reviews draft for completeness, compliance with stated format requirements, gap coverage, and consistency |
| **document-assembler** | claude-haiku-4-5 | Fast assembly — compiles final document with executive summary, table of contents, response sections, appendices, and pricing framework |

## MCP Servers

| Server | Package | Use |
|---|---|---|
| **filesystem** | `@modelcontextprotocol/server-filesystem` | Read RFP input docs, knowledge base, past proposals; write intermediate JSON and final output |
| **sequential-thinking** | `@modelcontextprotocol/server-sequential-thinking` | Structured reasoning for requirement-to-capability matching and compliance analysis |
| **memory** | `@modelcontextprotocol/server-memory` | Persistent knowledge graph of company capabilities, past proposal excerpts, and win/loss patterns |

## Workflow: respond-to-rfp (6 phases)

### Phase 1: parse-rfp (agent: rfp-parser)
- **Input**: `input/rfp-document.md` (or .txt, .pdf converted to text)
- **Output**: `data/parsed-requirements.json`
- **What it does**: Reads the RFP document, identifies all sections and sub-sections, extracts each requirement with:
  - `id`: sequential requirement ID (REQ-001, REQ-002, ...)
  - `section`: which RFP section it belongs to
  - `text`: the actual requirement text
  - `type`: mandatory | optional | desirable
  - `response_format`: narrative | table | yes-no | reference
  - `evaluation_weight`: high | medium | low (if stated in RFP)
- Also extracts: submission deadline, format requirements, page limits, evaluation criteria

### Phase 2: match-capabilities (agent: capability-matcher)
- **Input**: `data/parsed-requirements.json`, `knowledge-base/capabilities.yaml`, `knowledge-base/past-proposals/`
- **Output**: `data/capability-mapping.json`
- **What it does**: For each requirement, uses sequential-thinking to:
  - Search company capabilities for matching strengths
  - Find relevant excerpts from past winning proposals
  - Score coverage: fully-covered | partially-covered | gap
  - Identify which past proposal sections can be reused
  - Flag requirements where the company cannot respond
- **Decision contract**:
  - `verdict`: "fully-covered" | "partial-gaps" | "cannot-respond"
  - `reasoning`: summary of coverage analysis
  - `coverage_score`: percentage of requirements fully covered
  - `gap_count`: number of requirements with no matching capability
- **Routing**: On "cannot-respond" → fail (stop pipeline). On "partial-gaps" → continue (gaps are noted for drafter to address honestly).

### Phase 3: draft-responses (agent: response-drafter)
- **Input**: `data/parsed-requirements.json`, `data/capability-mapping.json`, `knowledge-base/past-proposals/`, `knowledge-base/response-templates/`
- **Output**: `data/draft-sections/` (one JSON file per RFP section)
- **What it does**: For each section of the RFP:
  - Drafts a response that addresses every requirement in the section
  - Reuses and adapts language from past winning proposals where mapped
  - For gaps: drafts honest responses describing related capabilities or mitigation plans
  - Follows the response format specified in each requirement (narrative, table, yes/no)
  - Respects any page/word limits from the RFP
  - Each draft section includes: section_id, title, body_markdown, requirements_addressed[], word_count

### Phase 4: review-compliance (agent: compliance-reviewer)
- **Input**: `data/parsed-requirements.json`, `data/draft-sections/`, `data/capability-mapping.json`
- **Output**: `data/compliance-report.json`
- **What it does**: Reviews the complete draft against original requirements:
  - Checks every requirement has a corresponding response
  - Verifies response format matches what was requested
  - Checks for consistency across sections (no contradictions)
  - Validates word/page limits are respected
  - Flags any boilerplate or generic language that should be customized
  - Scores overall response quality
- **Decision contract**:
  - `verdict`: "compliant" | "needs-revision" | "non-compliant"
  - `reasoning`: summary of compliance findings
  - `issues_count`: number of issues found
  - `critical_issues`: number of blocking issues
  - `revision_notes`: array of specific fixes needed
- **Routing**: On "needs-revision" → rework back to draft-responses (max 2 attempts). On "non-compliant" → fail.

### Phase 5: assemble-document (agent: document-assembler)
- **Input**: `data/parsed-requirements.json`, `data/draft-sections/`, `data/compliance-report.json`, `config/document-template.yaml`
- **Output**: `output/rfp-response.md`, `output/rfp-response-meta.json`
- **What it does**: Assembles the final response document:
  - Executive summary (generated from key strengths and differentiators)
  - Table of contents
  - Response sections in RFP-specified order
  - Compliance matrix (requirement → response location cross-reference)
  - Pricing framework section (from template)
  - Appendices (team bios, case studies, certifications — from knowledge base)
  - Cover letter
- Also generates metadata: total word count, sections count, requirements addressed count, submission checklist

### Phase 6: generate-submission-checklist (command phase)
- **Command**: bash script that validates the final output
- **What it does**: 
  - Checks output file exists and is non-empty
  - Counts sections and requirements coverage
  - Validates no placeholder text remains (e.g., `[TODO]`, `[INSERT]`)
  - Writes `output/submission-checklist.json` with pass/fail status

## Decision Contracts

### match-capabilities verdict
```json
{
  "verdict": "fully-covered | partial-gaps | cannot-respond",
  "reasoning": "string",
  "coverage_score": 85,
  "gap_count": 3,
  "total_requirements": 24
}
```

### review-compliance verdict
```json
{
  "verdict": "compliant | needs-revision | non-compliant",
  "reasoning": "string",
  "issues_count": 5,
  "critical_issues": 0,
  "revision_notes": ["Fix section 3.2 format — should be table not narrative", "..."]
}
```

## Directory Layout

```
examples/rfp-responder/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   └── mcp-servers.yaml
├── config/
│   ├── rfp-config.yaml          # Default settings (company name, formatting prefs)
│   └── document-template.yaml   # Output document structure template
├── knowledge-base/
│   ├── capabilities.yaml        # Company capabilities catalog
│   ├── past-proposals/
│   │   ├── cloud-migration-2025.md
│   │   └── data-platform-2025.md
│   ├── response-templates/
│   │   ├── executive-summary.md
│   │   ├── pricing-framework.md
│   │   └── team-bios.md
│   └── certifications.yaml      # Company certifications and compliance
├── input/
│   └── rfp-document.md          # Place RFP document here
├── scripts/
│   └── validate-output.sh       # Submission validation script
├── data/                        # Intermediate outputs (gitignored)
│   ├── parsed-requirements.json
│   ├── capability-mapping.json
│   ├── draft-sections/
│   └── compliance-report.json
├── output/                      # Final deliverables
│   ├── rfp-response.md
│   ├── rfp-response-meta.json
│   └── submission-checklist.json
├── CLAUDE.md
├── PLAN.md
└── README.md
```

## Config Files

### rfp-config.yaml
```yaml
company:
  name: "Acme Solutions Inc."
  tagline: "Enterprise technology solutions"
  founded: 2015
  employees: 250

defaults:
  response_tone: professional
  max_section_words: 2000
  include_pricing: true
  include_appendices: true

submission:
  format: markdown
  naming_convention: "RFP-Response-{company}-{date}"
```

### document-template.yaml
```yaml
sections:
  - id: cover-letter
    title: "Cover Letter"
    source: template
    template: response-templates/cover-letter.md

  - id: executive-summary
    title: "Executive Summary"
    source: generated
    max_words: 500

  - id: toc
    title: "Table of Contents"
    source: auto-generated

  - id: responses
    title: "Detailed Responses"
    source: drafted
    note: "Ordered to match RFP section structure"

  - id: compliance-matrix
    title: "Compliance Matrix"
    source: auto-generated
    format: table

  - id: pricing
    title: "Pricing Framework"
    source: template
    template: response-templates/pricing-framework.md

  - id: appendices
    title: "Appendices"
    subsections:
      - team-qualifications
      - case-studies
      - certifications
```

### capabilities.yaml (sample structure)
```yaml
capabilities:
  - id: cloud-infrastructure
    name: "Cloud Infrastructure & Migration"
    description: "Full-stack cloud architecture, migration, and managed services across AWS, Azure, and GCP"
    keywords: [cloud, migration, AWS, Azure, GCP, infrastructure, DevOps]
    past_wins: [cloud-migration-2025]
    certifications: [AWS-SAP, Azure-Expert, GCP-PCA]

  - id: data-engineering
    name: "Data Engineering & Analytics"
    description: "End-to-end data pipelines, warehousing, BI dashboards, and ML model deployment"
    keywords: [data, analytics, pipeline, warehouse, BI, machine learning]
    past_wins: [data-platform-2025]

  - id: cybersecurity
    name: "Cybersecurity & Compliance"
    description: "Security assessments, SOC operations, compliance frameworks (SOC2, HIPAA, FedRAMP)"
    keywords: [security, compliance, SOC2, HIPAA, FedRAMP, penetration testing]
    certifications: [CISSP, CISM, SOC2-Type2]
```

## Key Design Decisions

1. **Model selection**: Haiku for fast extraction/assembly (parser, assembler), Sonnet for deep reasoning (matcher, drafter, reviewer). Matcher needs sequential-thinking for multi-step requirement analysis.

2. **Rework loop on compliance**: The compliance-reviewer can send drafts back to the response-drafter with specific revision notes. Max 2 rework cycles prevents infinite loops while allowing iterative improvement.

3. **Memory MCP for knowledge graph**: Company capabilities and past proposal effectiveness are stored in a persistent knowledge graph. This means the system gets better over time — winning response patterns are reinforced.

4. **Honest gap handling**: When a requirement can't be fully met, the drafter writes honest responses about related capabilities rather than fabricating claims. This is both ethical and strategically sound (evaluators value honesty).

5. **Compliance matrix as cross-reference**: The final document includes a requirement-to-response-location matrix, making it easy for RFP evaluators to verify every requirement was addressed.

6. **Fail-fast on cannot-respond**: If the capability matcher determines the company fundamentally cannot respond to this RFP (too many critical gaps), the pipeline stops early rather than wasting effort drafting a losing response.
