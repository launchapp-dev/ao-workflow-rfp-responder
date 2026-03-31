# RFP Response Automation

Automated pipeline that parses RFP requirement documents, matches company capabilities against
each requirement, drafts section-by-section responses from a knowledge base of past proposals,
reviews for compliance, and assembles a complete submission-ready response document.

## Workflow Diagram

```
input/rfp-document.md
        │
        ▼
┌─────────────────┐
│   parse-rfp     │  rfp-parser (haiku)
│                 │  Extracts requirements,
│                 │  sections, submission rules
└────────┬────────┘
         │ data/parsed-requirements.json
         ▼
┌─────────────────────┐
│ match-capabilities  │  capability-matcher (sonnet)
│                     │  Maps each req → company caps
│                     │  Uses sequential-thinking +
│                     │  memory (knowledge graph)
└──────────┬──────────┘
           │
     ┌─────┴──────────┐
     │                │
  fully-covered   partial-gaps
  cannot-respond ──► STOP (fail)
     │                │
     └─────┬──────────┘
           │ data/capability-mapping.json
           ▼
┌─────────────────────┐
│  draft-responses    │◄──── rework (max 2x)
│                     │      │
│  response-drafter   │      │
│  (sonnet)           │      │
│  data/draft-sections/      │
└──────────┬──────────┘      │
           │                 │
           ▼                 │
┌─────────────────────┐      │
│ review-compliance   │      │
│                     │      │
│ compliance-reviewer │──────┘ needs-revision
│ (opus)              │
└──────────┬──────────┘
           │ compliant
           ▼
┌─────────────────────┐
│ assemble-document   │  document-assembler (haiku)
│                     │  Cover letter, exec summary,
│                     │  TOC, responses, compliance
│                     │  matrix, pricing, appendices
└──────────┬──────────┘
           │ output/rfp-response.md
           ▼
┌─────────────────────┐
│  validate-output    │  bash script
│  (command phase)    │  Checks placeholders,
│                     │  required sections, coverage
└──────────┬──────────┘
           │
           ▼
  output/submission-checklist.json
  + Manual review & submission
```

## Quick Start

```bash
# 1. Drop your RFP document into input/
cp your-rfp.md input/rfp-document.md

# 2. Update knowledge base (first time setup)
# Edit knowledge-base/capabilities.yaml with your company's capabilities
# Edit knowledge-base/certifications.yaml with your certifications
# Edit config/rfp-config.yaml with your company name

# 3. Start the daemon
cd examples/rfp-responder
ao daemon start

# 4. Queue a response
ao queue enqueue \
  --title "rfp-gov-cloud-047" \
  --description "State of Exemplar cloud modernization RFP" \
  --workflow-ref respond-to-rfp

# 5. Watch it run
ao daemon stream --pretty

# 6. Review the output
cat output/rfp-response.md
cat output/submission-checklist.json
```

## Agents

| Agent | Model | Role |
|---|---|---|
| **rfp-parser** | claude-haiku-4-5 | Fast document parsing — extracts all requirements with metadata (type, format, weight) |
| **capability-matcher** | claude-sonnet-4-6 | Strategic analysis — maps requirements to company capabilities using sequential-thinking reasoning |
| **response-drafter** | claude-sonnet-4-6 | Content generation — drafts each section drawing from past proposals and knowledge base |
| **compliance-reviewer** | claude-opus-4-6 | Quality gate — thorough review of completeness, format compliance, and consistency |
| **document-assembler** | claude-haiku-4-5 | Final assembly — compiles all sections into the polished submission document |

## AO Features Demonstrated

| Feature | Where |
|---|---|
| **Multi-agent pipeline** | 5 specialized agents with distinct roles and models |
| **Decision contracts** | `match-capabilities` (coverage verdict) and `review-compliance` (compliance verdict) |
| **Rework loops** | `review-compliance → draft-responses` with max 2 iterations |
| **Fail-fast routing** | Pipeline stops if `cannot-respond` verdict — no wasted effort on losing bids |
| **Command phase** | `validate-output` runs bash validation script as final quality gate |
| **Model diversity** | Haiku (speed), Sonnet (reasoning), Opus (deep review) — right model for each job |
| **MCP: sequential-thinking** | Structured multi-step requirement-to-capability matching |
| **MCP: memory** | Persistent knowledge graph of company capabilities and winning patterns |
| **MCP: filesystem** | Reading RFP inputs, knowledge base, writing outputs |

## Requirements

### Tools
- `ao` CLI with daemon support
- `bash`, `jq` (for validate-output script)
- `node` / `npx` (for MCP servers)

### MCP Servers (auto-installed via npx)
- `@modelcontextprotocol/server-filesystem`
- `@modelcontextprotocol/server-sequential-thinking`
- `@modelcontextprotocol/server-memory`

### No External API Keys Required
This example uses only Claude models and local MCP servers — no third-party API keys needed.

## Customizing for Your Company

1. **`knowledge-base/capabilities.yaml`** — Add your real service offerings, past wins, and key metrics
2. **`knowledge-base/certifications.yaml`** — List your actual certifications with holder counts and expiry dates
3. **`knowledge-base/past-proposals/`** — Add markdown versions of past winning proposals as source material
4. **`knowledge-base/response-templates/`** — Customize cover letter, pricing framework, and team bios
5. **`config/rfp-config.yaml`** — Set your company name, default tone, and submission preferences

The more complete your knowledge base, the better the generated responses.

## Output Files

After a successful run:

| File | Description |
|---|---|
| `output/rfp-response.md` | Complete, assembled RFP response ready for review |
| `output/rfp-response-meta.json` | Coverage stats, word count, submission checklist |
| `output/submission-checklist.json` | Validation results + manual pre-submission steps |
| `data/parsed-requirements.json` | Structured requirements extracted from RFP |
| `data/capability-mapping.json` | Requirement-to-capability analysis with coverage scores |
| `data/compliance-report.json` | Compliance review findings |
