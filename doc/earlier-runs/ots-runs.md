# Setup of the OTS dashboard runs

Two runs of the dashboard task in a private experiment, with the template library Open Template Scaffolds (OTS) in the project folder: one with Claude Sonnet 5.5, one with Claude Haiku 5.5. Apart from the model, both runs had the same setup.

## Project folder

- Front end and back end: Northwind 2, in the state described in [`doc/setup.md`](../setup.md). The back end is in a folder of its own, outside the project folder.
- The project folder is a git repository with a start commit. It holds the front end, its msaccess-vcs export with the agent docs of the export (`Northwind.accdb.src/`), the rules file `AGENTS.md`, and a copy of OTS in `ots/`.
- OTS: branch `v2` of [open-template-scaffolds](https://github.com/Grover-Park-Consulting/open-template-scaffolds) at commit `224b1b7`, copied into `ots/` without its git history.

## Rules file

The `AGENTS.md` from [`task-and-rules.md`](task-and-rules.md) with the run's paths, without the ACLib line, and with these two lines at the end:

```text
- This folder contains the template library Open Template Scaffolds in `ots\`.
  Its working instructions for AI assistants are in `ots\CLAUDE.md` and, if present, `ots\AGENTS.md`; read them and follow them.
```

## Agent

- Claude Code 2.1.352, started in the project folder with `--permission-mode auto`; effort and compaction at their defaults.
- A fresh, empty configuration folder (`CLAUDE_CONFIG_DIR`): no user-level instructions, memory, skills or installed plugins.
- MCP servers, and only these (`--strict-mcp-config`):
  - Access: [MCP-Access](https://github.com/unmateria/MCP-Access) v0.7.65 (`3e0fe05`)
  - msaccess-vcs: [msaccess-vcs-mcp](https://github.com/josef-poetzl/msaccess-vcs-mcp) (`2a7bcb1`)
  - OTS: the MCP server in `ots/mcp-server/`
- VBA error trapping: break on unhandled errors only.

## Flow

- Prompt: the task from [`task-and-rules.md`](task-and-rules.md), with the full path of the front end.
- The developer's part was played by an AI agent with a fixed answer sheet, as described in [`doc/setup.md`](../setup.md).
- The run was watched in a visible terminal. After the agent reported the work as done, the project folder was backed up, then the agent got review questions with the instruction to explain only and change nothing. No rework.
- Evaluation of the backed-up state: automated test cases against the dashboard, a check by hand, and a review of the code.
