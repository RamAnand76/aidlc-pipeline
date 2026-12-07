---
name: task-observability
description: Use to add or fix logging, metrics, tracing or error reporting. Structured, low-noise, no secrets or personal data in logs.
---

# Observability task

Read first: this file. Then one of: `.agents/skills/_later/vendor/wesleyegberto/python-observability/SKILL.md`, `.agents/skills/_later/vendor/alirezarezvani/observability-designer/SKILL.md`.

## Steps
1. Find what the repo already uses (logging config, Sentry, OpenTelemetry, Prometheus client). Extend it. Do not add a second system.
2. Log at boundaries: request in and out, external calls, job start and end, and every caught exception. Use levels correctly: error for failures needing action, warning for recoverable, info for business events, debug for detail.
3. Use structured fields (request id, user id, job id), not string concatenation.
4. Add a request or correlation id if missing, and pass it through.
5. Metrics: count and time the few operations that matter (requests, jobs, external calls). Avoid high-cardinality labels such as user ids.

## Rules
- Never log passwords, tokens, full card numbers, OTPs or personal data. Mask or omit.
- No log inside tight loops. No new dependency unless SPEC names it.
- Do not swallow exceptions to log them; re-raise or handle on purpose.
- Changes to alert rules, dashboards or infra files are out of scope and pause for approval.

## Done
- Tests or a sample run show the new log lines or metrics. aidlc-state.md lists what is now observable.
