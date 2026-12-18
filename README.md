# Open agent experiment for Microsoft Access

AI agents build the same Access application in different configurations. Everything the agents
get is in this repository or publicly available, so anyone can repeat a run or add a configuration of their own
(another rule set, a knowledge base, other tools).

This is a test bench, not a rule set or framework for building Access applications. The rules
file and the role files stay as short as the runs need; they are what is being tested, not a
recommendation. Rule sets such as OTS are configurations to test here, not something this
repository replaces.

## Folders

| Folder | For | Content |
|---|---|---|
| [`project/`](project/) | the agents | The configuration: rules file, guidelines, tools, later role files. Copied 1:1 into the run's project folder. |
| [`tasks/`](tasks/) | the agents | One folder per task. A task starts only with `ticket.md`, written as if it came from a ticket system (type, who reported it, their own words), plus `environment.md` about the application. Whether a spec is written from it is up to the configuration. A run gets exactly one task, copied into `task/` of the project folder; the agents see nothing else. |
| [`doc/`](doc/) | whoever runs the experiment | Structure, setup, description of this branch's configuration, earlier runs |
| `scripts/` | whoever runs the experiment | Build the guidelines index, set up the project folder of a run; coming: build the test database from the Northwind 2 template |
| `runs/` | whoever runs the experiment | Logs and results of your own runs; ignored by git, they stay local |

The guidelines in `project/guidelines/` are small files on purpose, even where they hold only a line:
a configuration can add, change or replace a guideline without touching `project/AGENTS.md`.
`scripts/New-GuidelinesIndex.ps1` then rebuilds the index.

Everything outside `project/` is the same in every branch, except `doc/configuration.md`.

## Branches and tags

| Name | What it is |
|---|---|
| `main` | What all configurations share; documentation and scripts |
| `config/<name>` | A configuration: changes only `project/` and describes itself in `doc/configuration.md` |
| `config/<name>/v<n>` (tag) | A stored state of a configuration; runs start from it |
| `fix/…`, `wip/…` | Work branches for changes and pull requests; never used for a run |

A configuration is named after its base plus what it adds, e.g. `config/roles-aclib` =
`config/roles` + ACLib, and is compared with that base. Changes flow from `main` down the
chain by merge. Details: [`doc/structure.md`](doc/structure.md).