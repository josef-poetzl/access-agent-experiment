# Setup

## Prerequisites

- Windows with Microsoft Access. The setup script links tables via DAO: with 64-bit Office, run it
  in 64-bit PowerShell.
- git, and msaccess-vcs with its command line and Access add-in (the script puts a source export
  of the front end into the start commit).
- MCP servers in every configuration: [MCP-Access](https://github.com/unmateria/MCP-Access) and
  [msaccess-vcs-mcp](https://github.com/josef-poetzl/msaccess-vcs-mcp). Further tools only in the
  configurations that test them, listed in `project/tools.json`; libraries such as OTS are fetched
  by the setup script.
- Test database: Northwind 2 (Access template), split into front end and back end, in the state
  the task needs:
  - `order-dashboard`: a development front end with the linked tables, the layout form `_Design`
    and the module `modTableDataMacros`; back end with the 20 data tables.
  - `order-dashboard-app`: the full application. Front end with all forms, reports, queries and
    modules and the local tables `USysRibbons`, `Strings`, `NorthwindFeatures` and
    `Catalog_TableOfContents`; back end with the other 25 tables.

  TODO: how to get it; a script will build it from the template.
- A trusted location (with subfolders) for the project folder.

## Local tool commands

Copy `scripts/tools.local.example.json` to `tools.local.json` in the repository root (ignored by
git) and fill in how your installation starts each MCP server and where the msaccess-vcs command
line is.

## Set up a run

```powershell
.\scripts\New-Project.ps1 -Config <configuration> -Task <task> `
    -ProjectFolder <project folder> -FrontEnd <path of the test front end> -BackEnd <path of the test back end>
```

- Everything comes from the configuration you name (tag or branch), not from your working tree.
- The project folder gets `project/` of the configuration, the task in `task/` with the paths
  filled in, the front end with its tables linked to the back end, the libraries of
  `tools.json`, the source export, and a git repository with a start commit.
- `-BackEndFolder <folder>`: where the back end goes; default: the project folder.
- `-ToolRef @{ <library> = '<branch>' }`: the branch of a library; without it, the script lists
  the branches of the library's repository and suggests its default branch. The start commit records the commit it
  got.
- Next to the project folder: `mcp.claude.json` (MCP configuration for Claude Code) and
  `setup-info.json` (configuration, task, library commits, start commit).
- In the options of the export (`vcs-options.json`) the script allows `vcs_run_vba`, which msaccess-vcs turns off by
  default: the agent can then run VBA code directly, for example to read a property in Access.
- The export opens the front end in an Access instance of its own and closes it afterwards. Don't
  start Access while it runs: the script would take that instance for the export's.

## Start the agent

- Claude Code, in the project folder: `claude --strict-mcp-config --mcp-config <path>\mcp.claude.json`.
  Claude Code reads `AGENTS.md` if there is no `CLAUDE.md`. Your user-level instructions, memory
  and skills apply too; to leave them out, point `CLAUDE_CONFIG_DIR` to an empty folder.
- Codex: TODO (the script does not generate its tool configuration yet).
- Start prompt: `tasks/<task>/prompt.md`; the script shows it at the end. A configuration with
  roles may add to it; its `doc/configuration.md` says how.
- Model and effort: your choice.

## During the run

- Someone plays the developer: answers the agent's questions and, where the flow has them, gives
  the approvals. Whether that is you or an agent with your own answer sheet is up to you.
- Runs are comparable when configuration, task and library states are the same; the start commit
  and `setup-info.json` record them.
- Logs and results can go into `runs/`, which git ignores.
