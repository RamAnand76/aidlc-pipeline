# Security policy

## Reporting a vulnerability
Please do not open a public issue. Use GitHub's private "Report a vulnerability" button on the Security tab of this repository. You will get an acknowledgement within 5 business days.

## Supported versions
Only the latest minor release receives fixes while the project is below 1.0.

## Scope
This tool runs AI coding agents on your machine, so these are in scope:
- a way for text inside a repo, spec, web page or Figma file to make the agent act outside its allowed scope
- a way to make the runner push, publish, delete outside the working tree, or leak a secret
- a bypass of the diff-scope, secret, or dependency gates
- tampering with vendored skills that `vendor-verify` does not catch

See `docs/threat-model.md` for what the design protects against and what it does not.
