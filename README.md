# OMP Academic Writing Agents

Standalone OMP-native package for Academic Writing Agents.

It installs:

- `/academic` slash command
- `academic` skill and the 30 academic-writing principles
- 12 specialist OMP task agents
- read-only academic advisor roster (`WATCHDOG.yml`, 6 advisors)

This repository contains only the OMP-native package; it does not include the Claude Code plugin wrapper.

## Get the package

```bash
git clone https://github.com/Zijie-Tian/omp-academic-writing-agents.git
cd omp-academic-writing-agents
```

## Install user-level

Installs globally under `~/.omp/agent`:

```bash
./install.sh --scope user
```

Use this when you want `/academic` and the specialist agents available in every OMP session.

## Install project-level

Installs into a project-local `.omp` directory:

```bash
./install.sh --scope project --project /path/to/paper-repo
```

If `--project` is omitted, the current working directory is used:

```bash
./install.sh --scope project
```

Use this when you want the academic-writing agents to travel with one paper/thesis repository.

After project-level installation, start OMP from the project root so `.omp/commands`, `.omp/skills`, and `.omp/agents` are discoverable.


## Project advisors

The installer also places a read-only academic advisor roster at `.omp/WATCHDOG.yml` for project installs and `~/.omp/agent/WATCHDOG.yml` for user installs.

Placing `WATCHDOG.yml` does not activate the advisor runtime by itself. Start OMP with advisors enabled, run `/advisor on`, or set:

```yaml
modelRoles:
  advisor: your-provider/your-model:medium

advisor:
  enabled: true
```

The advisors stay read-only and recommend checker/action/re-check task-agent sequences to the primary agent. They do not edit files or call task agents themselves.

## Dry run

Print what would be copied without writing files:

```bash
./install.sh --scope user --dry-run
./install.sh --scope project --project /tmp/omp-academic-test --dry-run
```

## Overwrite behavior

By default, existing files are skipped. Use `--force` to overwrite:

```bash
./install.sh --scope user --force
```

## Usage

Restart OMP or open a new OMP session after installing so file-based slash commands are rediscovered.

Then run:

```text
/academic review main.tex
/academic polish abstract
/academic audit bibliography
/academic prepare for submission
```

## Model roles

The installed agents do not set a fixed model by default, so they inherit the active/task model. If you want a documentation-specific model, configure one in OMP, for example:

```yaml
modelRoles:
  DOCS: your-provider/your-model:high
```

Then optionally add `model: pi/DOCS` to the installed agent frontmatter.

## Safety model

The orchestrator follows review-then-act:

1. Read-only reviewers diagnose issues.
2. The main agent synthesizes findings.
3. Action agents edit only when the user explicitly requested modifications or approved the deployment plan.

The installer does not modify `~/.omp/agent/config.yml` or project `.omp/config.yml`, and it does not enable the advisor runtime. It does install `WATCHDOG.yml`; activate advisors with `/advisor on`, `omp --advisor`, or `advisor.enabled: true` with `modelRoles.advisor` configured. It does not create `.review/` files.
