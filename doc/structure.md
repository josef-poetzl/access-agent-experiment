# Structure: branches, tags, runs

## Names

- Configuration branches: `config/<name>`, the name in lowercase letters, digits and hyphens,
  named after its base plus what it adds, e.g. `config/roles-aclib` = `config/roles` + ACLib.
- A tag stores a state of a configuration: `config/<name>/v<n>`. Runs start only from such a tag;
  several runs can use the same one. A change to the configuration gets a new tag.
- Work branches: `fix/…` or `wip/…`. They prepare a change or a pull request and are deleted
  after the merge. A fix changes the configuration branch, then a new tag follows.
- Tasks: `tasks/<task>/`, the name in lowercase letters, digits and hyphens.
- Results: `runs/<name>/v<n>/<task>/<run>/`, e.g. `runs/roles/v1/order-dashboard/sonnet-1/`.

## Configurations are branches

- A configuration says how the agent works (rules, roles, tools); a task says what it builds.
  Every configuration can run every task.
- `project/` in `main` holds what all configurations share: the rules file and the tools.
- Each configuration is a branch based on exactly one other branch, e.g.
  `main → config/baseline → config/roles → config/roles-aclib`. A combination also has one base;
  the other part is brought in once by merge or cherry-pick, after that only the base is followed.
- A configuration changes only `project/` and describes itself in `doc/configuration.md` (base,
  tools, flow, expectation). In `main` that file holds only its title.
- The tools of a configuration are listed agent-neutrally in `project/tools.json`. No
  agent-specific files in `project/`; the setup script generates the tool configuration for the
  chosen agent from that list. `tools.json` is for the setup only and is not copied into the
  project folder.
- Additions go into their own block or section at the end (`project/AGENTS.md`,
  `doc/configuration.md`), so combinations merge without conflicts.
- Comparing a configuration with its base shows exactly what makes the difference.

## New configurations

- Simplest: in your fork, create a branch from its base and change only `project/` and
  `doc/configuration.md`. Nothing needs to come back here.
- To add it here: open an issue with name and base. The branch is created from the base, then
  send your pull request into it.

## New tasks

- A new task is a folder in `tasks/`, added to `main` (in your fork or by pull request). It reaches
  the configurations with the next merge down the chain.

## Everything else is the same

- Everything outside `project/`, except `doc/configuration.md`, is the same in every branch:
  tasks, documentation and scripts. It is changed only in `main`. A tag therefore also stores
  the state of the tasks.
- Changes are passed down the chain by merge (`main → config/baseline → config/roles → …`), never
  upwards. Collect them and pass them down once before a round of runs, so the graph stays
  readable.
- Rebase only while a branch is local and has no tag yet. Once a branch is pushed or tagged, only
  merge: no rewritten history.

## Runs

- The setup script copies `project/` from the tag (except `tools.json`) into a project folder of your choice, adds
  exactly one task from `tasks/<task>/` as `task/` and the test database, and creates a git
  repository there with a start commit that names the tag and the task. The agent works on top of
  it, so the diff from the start commit shows what it did. It sees nothing else from this
  repository.
- Logs and results go into `runs/<name>/v<n>/<task>/<run>/`, with tag, task, agent, model and
  effort in the log. Git ignores the contents of `runs/`: results stay local and are not part of
  the repository.
- Runs on the same tag and task have the same setup. Runs on different configurations are
  comparable if their tags are based on the same state of `main`.
