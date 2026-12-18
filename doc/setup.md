# Setup

- Database: Northwind 2 (Access template). TODO: how to get it. A script will build the test
  database from the template, in exactly the state the task's `environment.md` describes: front
  end and back end with all 20 tables linked, the layout form `_Design`, the module
  `modTableDataMacros`.
- Folders: you choose them. The project folder must be a trusted location; the back end can be in
  the project folder or elsewhere (note your choice when you compare runs). The setup script
  fills the task into `task/` (its only change in `project/`), fills in the paths in the task's
  `environment.md` and links the tables.
- Tools in every configuration: the MCP servers for msaccess-vcs and for Access. Further tools
  (ACLib, AccUnit) only in the configurations that test them, listed in `project/tools.json`.
  TODO: links and versions.
- Agents: Claude Code and Codex. Both read `project/AGENTS.md` (Claude Code only if there is no
  `CLAUDE.md`). Run the agent with a clean configuration: no user-level instructions or memory.
- Model and effort: noted per run.
- The developer's part (answering questions and, where the flow has one, the approval steps) is
  played by an AI agent with a fixed answer sheet, so every run gets the same answers. Questions
  the sheet doesn't cover go to a human; the answer is logged and added to the sheet. Runs are
  watched, with notes taken as they go.
