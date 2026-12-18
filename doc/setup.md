# Setup

## Prerequisites

- Windows with Microsoft Access. The setup script links tables via DAO: with 64-bit Office, run it
  in 64-bit PowerShell.
- git and the msaccess-vcs command line (the script puts a source export of the front end into
  the start commit).
- MCP servers in every configuration: [MCP-Access](https://github.com/unmateria/MCP-Access) and
  [msaccess-vcs-mcp](https://github.com/josef-poetzl/msaccess-vcs-mcp). Further tools only in the
  configurations that test them, listed in `project/tools.json`; libraries such as OTS are fetched
  by the setup script.
- Test database: Northwind 2 (Access template), in the state the task's `environment.md`
  describes. TODO: how to get it; a script will build it from the template.
- A trusted location (with subfolders) for the project folder.

## Local tool commands

Copy `scripts/tools.local.example.json` to `tools.local.json` in the repository root (ignored by
git) and fill in how your installation starts each MCP server and where the msaccess-vcs command
line is.

## Set up a run

```powershell
.\scripts\New-Project.ps1 -Config config/ots/v1 -Task order-dashboard `
    -ProjectFolder C:\Work\Northwind -BackEndFolder C:\Work\Northwind-BE `
    -FrontEnd <test front end> -BackEnd <test back end> -ToolRef @{ ots = 'v2' }
```

- Everything comes from the configuration you name (tag or branch), not from your working tree.
- The project folder gets `project/` of the configuration, the task in `task/` with the paths
  filled in, the front end with its tables linked to the back end, the libraries of
  `tools.json`, the source export, and a git repository with a start commit.
- The back end can be in the project folder or elsewhere; note your choice when you compare runs.
- `-ToolRef` sets the branch of each library; without it, the script lists the branches of the
  library's repository and suggests its default branch. The start commit records the commit it
  got; compare runs only with the same state.
- Next to the project folder: `mcp.claude.json` (MCP configuration for Claude Code) and
  `setup-info.json` (configuration, task, library commits, start commit).

## Start the agent

- Claude Code, in the project folder: `claude --strict-mcp-config --mcp-config <path>\mcp.claude.json`,
  with a clean configuration (`CLAUDE_CONFIG_DIR` set to an empty folder): no user-level
  instructions, memory or skills. Claude Code reads `AGENTS.md` if there is no `CLAUDE.md`.
- Codex: TODO (the script does not generate its tool configuration yet).
- Start prompt: `tasks/<task>/prompt.md`; the script shows it at the end. A configuration with
  roles may add to it; its `doc/configuration.md` says how.
- Model and effort: your choice; note them per run.

## During the run

- Someone plays the developer: answers the agent's questions and, where the flow has them, gives
  the approvals. Whether that is you or an agent with your own answer sheet is up to you; note it
  when you compare runs.
- Logs and results: `runs/<name>/v<n>/<task>/<run>/`, see [`structure.md`](structure.md).
