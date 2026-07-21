# theos-playbook

Company-wide "HOW we build" methodology for Theos. See `CLAUDE.md` for the full working
agreement.

## Setup (required for every developer machine, including new hires)

This repo, `theos-registry`, and `residoro` must be checked out as sibling folders under one
parent directory (see `Theos.code-workspace` at that parent level). After cloning all three:

```
bash theos-playbook/scripts/link-skills.sh
```

This symlinks `theos-playbook/.claude/skills` into `theos-registry/.claude/skills`, so Claude
Code's tracer-bullet-workflow skills (`registry-index`, `tracer-bullet-loop`,
`new-doc-scaffolder`) are discoverable no matter which of the two repos is the working
directory. Re-run it any time a fresh clone is missing the symlink. Start a new Claude Code
session afterward — skills are discovered at session start, not picked up mid-session.