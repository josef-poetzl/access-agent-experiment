# Configuration: ots

- Base: `main`.
- Adds: Open Template Scaffolds (OTS), a template library with its own working instructions
  and MCP server, copied into `ots/` of the project folder.
- OTS state: chosen at setup (any branch of the OTS repository; `project/tools.json` suggests
  one). The setup records branch and commit in the start commit. To compare runs, use the
  same OTS state.
- Flow: as OTS's own instructions describe; nothing added here.
- The OTS MCP server (`ots/mcp-server/server.py`) needs Python with the packages from
  `ots/mcp-server/requirements.txt` (`mcp`, `pyyaml`); set that Python in `tools.local.json`.
- OTS keeps settings outside the project folder, in `%LOCALAPPDATA%\OpenTemplateScaffolds`
  (where its lessons are stored). A later run finds them there: OTS doesn't ask for the location
  again and can read the lessons of earlier runs.
