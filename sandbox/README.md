# Sandbox

`run-sandboxed.sh` runs the pipeline in a container: non-root user, all capabilities dropped,
only your project mounted, only ANTHROPIC_API_KEY passed in. No SSH keys, no cloud credentials.

Limits you should know:
- The network allowlist (`.aidlc/policy/network-allowlist.txt`) is a list, not an enforcer.
  Enforce it with a firewall rule or an egress proxy on the machine or container network.
- The container still needs to reach api.anthropic.com, so it is not fully offline.
- Mounted project files are writable by the agent. That is why it works on a branch and never pushes.
- `--read-only` plus tmpfs may need adjusting for your tools (pip cache, flutter SDK). Test it once.
