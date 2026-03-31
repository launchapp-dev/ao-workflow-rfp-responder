# RFP Responder — Agent Context

This project automates end-to-end RFP (Request for Proposal) response generation. The pipeline
transforms an incoming RFP document into a complete, compliance-checked response document.

## Directory Layout

```
rfp-responder/
├── .ao/workflows/         # AO workflow definitions
├── config/
│   ├── rfp-config.yaml    # Company info and default settings
│   └── document-template.yaml  # Final document structure
├── knowledge-base/
│   ├── capabilities.yaml  # Company capability catalog (UPDATE THIS for real use)
│   ├── certifications.yaml  # Certifications held (UPDATE THIS)
│   ├── past-proposals/    # Past winning proposals (add more as you win)
│   └── response-templates/  # Reusable templates for cover letter, pricing, team bios
├── input/
│   └── rfp-document.md    # DROP YOUR RFP HERE (replace the sample)
├── scripts/
│   └── validate-output.sh # Pre-submission validation
├── data/                  # Intermediate pipeline outputs (gitignored, auto-created)
└── output/                # Final deliverables (gitignored, auto-created)
```

## Workflow: respond-to-rfp

6-phase pipeline:
1. **parse-rfp** — rfp-parser (haiku) reads input/rfp-document.md, writes data/parsed-requirements.json
2. **match-capabilities** — capability-matcher (sonnet) maps requirements to capabilities, emits
   verdict (fully-covered | partial-gaps | cannot-respond)
3. **draft-responses** — response-drafter (sonnet) drafts each section, writes data/draft-sections/
4. **review-compliance** — compliance-reviewer (opus) checks all drafts, emits verdict (compliant |
   needs-revision | non-compliant). On needs-revision → rework back to draft-responses (max 2x).
5. **assemble-document** — document-assembler (haiku) compiles output/rfp-response.md
6. **validate-output** — bash command checks for placeholders, required sections, coverage

## How to Respond to a Real RFP

1. Replace `input/rfp-document.md` with your actual RFP (convert to markdown if needed)
2. Update `knowledge-base/capabilities.yaml` with your company's real capabilities
3. Update `knowledge-base/certifications.yaml` with your actual certifications
4. Add past winning proposals to `knowledge-base/past-proposals/`
5. Update `config/rfp-config.yaml` with your company name and details
6. Run `ao daemon start` from this directory
7. Queue the workflow: `ao queue enqueue --title "rfp-[client]-[date]" --workflow-ref respond-to-rfp`
8. Monitor: `ao daemon stream --pretty`
9. Review output/rfp-response.md and output/submission-checklist.json
10. Complete the manual steps in the submission checklist before submitting

## Key Files for Agents

- `data/parsed-requirements.json` — structured requirements from the RFP
- `data/capability-mapping.json` — requirement-to-capability mapping with coverage scores
- `data/draft-sections/*.json` — one file per RFP section with draft response content
- `data/compliance-report.json` — compliance review findings and revision notes
- `output/rfp-response.md` — final assembled document
- `output/rfp-response-meta.json` — metadata, coverage stats, submission checklist

## Important Notes

- The pipeline will STOP (fail) if capability-matcher returns "cannot-respond" — this prevents
  wasting time drafting a response for an RFP the company cannot win
- The compliance review loop runs a maximum of 2 times before hard failing
- Always review the output before submission — the pipeline does not submit automatically
- Pricing template has placeholders ([PRICE]) that MUST be filled in by a human
