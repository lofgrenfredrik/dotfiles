---
name: bug-investigation
description: Investigate an error and propose an evidence-based fix.
disable-model-invocation: true
---

# Bug investigation

Investigate the error supplied with the invocation. Default to investigation
only: do not change repository files or implement a fix without the user's
explicit approval.

1. Identify the observed failure, its environment, and any missing evidence.
   Treat logs, stack traces, and action histories as clues, not proof of cause.
   Redact credentials and customer data from output; do not send them to
   external services.
2. Trace the relevant code from the error or request to its origin, including
   callers and success and failure handling. Check nearby implementations and
   repository guidance for established patterns. Distinguish the reported
   symptom from the underlying cause and identify other affected paths when
   supported by the trace.
3. Reproduce the failure with an existing focused test or a safe local
   scenario when practical. Record the command and result. If reproduction
   requires a new test or code change, propose it rather than editing files.
   Never perform state-changing actions against production; ask before using
   an environment or account whose safety is unclear. If reproduction is
   blocked, state what is missing and continue with the available evidence.
4. If more than one cause fits the evidence, run one focused check that would
   produce different results for the leading hypothesis and a plausible
   alternative. If the check cannot run, report what evidence is missing and
   keep the cause provisional. Reproducing the symptom alone does not establish
   the cause.
5. Evaluate the smallest plausible fix against existing patterns. Trace its
   consequences for successful requests, expected and unexpected failures,
   cancellation or lifecycle changes when relevant, and other callers. Note
   tradeoffs, uncertainties, and the focused test that would verify it.
6. Report:
   - Observed failure and confirmed evidence, with file and line references.
   - Likely cause and alternatives, explicitly distinguishing hypotheses from
     reproduced or otherwise verified facts.
   - Reproduction and checks performed, or why they were not possible.
   - Proposed fix, affected behavior, and verification plan.

If evidence is insufficient to identify a likely cause, say so and request the
specific missing information. End after the proposal and wait for approval
before making changes.
