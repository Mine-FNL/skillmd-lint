<div align="center">

# 🩺 skillmd-lint

**Lint and validate `SKILL.md` files against the open SKILL.md spec.**
CI-friendly. Offline. No API key. Schema-validated.

[![CI](https://github.com/Mine-FNL/skillmd-lint/actions/workflows/ci.yml/badge.svg)](https://github.com/Mine-FNL/skillmd-lint/actions)
[![Python 3.10+](https://img.shields.io/badge/python-3.10+-blue.svg)](https://www.python.org/downloads/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![v1.5.0](https://img.shields.io/badge/version-1.5.0-blueviolet.svg)](CHANGELOG.md)
[![Coverage 100%](https://img.shields.io/badge/coverage-100%25-brightgreen.svg)](.github/workflows/ci.yml)
[![Schema](https://img.shields.io/badge/json--schema-2020--12-blue)](skillmd_frontmatter.schema.json)
[![Docs](https://img.shields.io/badge/docs-site-blue)](https://mine-fnl.github.io/skillmd-lint/)

⭐ **[Star this repo](https://github.com/Mine-FNL/skillmd-lint)** if it saves you time — it is how other SKILL.md authors find it.

</div>

---

## Demo

Real output on a deliberately broken skill — no edits, no cherry-picking:

```bash
mkdir -p /tmp/demo-skill && cat > /tmp/demo-skill/SKILL.md <<'EOF'
---
name: My Skill!
desription: Helps with stuff.
tags: [Linting, linting]
version: 1.0
---

## When to use

Use it.
EOF

skillmd-lint /tmp/demo-skill
```

```text
/tmp/demo-skill/SKILL.md
  ✗ error    : name 'My Skill!' must be lowercase kebab-case (letters, digits, single hyphens; no leading/trailing/double hyphens; no underscores or uppercase letters)  [E004]
  ✗ error    : `description` is missing or empty  [E007]
  ⚠ warning  : body has 3 lines; spec recommends at least 20  [W003]
  ⚠ warning  : body has no concrete examples; skills with examples are significantly more reliable in practice  [W006]
  ⚠ warning  : frontmatter key 'desription' looks like a typo; did you mean 'description'?  [W008]
  ⚠ warning  : `version` '1.0' is not valid semver (expected e.g. '1.0.0' or '1.0.0-rc.1')  [W010]
  ⚠ warning  : no '## Pitfalls to avoid' (or equivalent) section; documenting common mistakes sharply improves skill reliability  [W012]
  ⚠ warning  : tag 'Linting' must be lowercase kebab-case (letters, digits, single hyphens; no underscores, spaces, or uppercase)  [W013]
  ✗ error    : `version` must be a string with quotes around it (got float: 1.0)  [E011]

✗ 3 error(s), 6 warning(s)
```

Exit code **1**. A clean skill exits **0**:

```bash
skillmd-lint --strict --schema examples/api-pagination/
```

```text
  ✓ examples/api-pagination/SKILL.md: ok

✓ all 1 file(s) passed
```

## Install

`skillmd-lint` is **not on PyPI yet** — install it straight from GitHub.
Every command below is verified to work:

```bash
# Recommended: isolated CLI install
pipx install git+https://github.com/Mine-FNL/skillmd-lint.git

# uv
uv tool install git+https://github.com/Mine-FNL/skillmd-lint.git

# pip (inside a virtualenv)
pip install "skillmd-lint @ git+https://github.com/Mine-FNL/skillmd-lint.git"
```

Pin a release:

```bash
pipx install git+https://github.com/Mine-FNL/skillmd-lint.git@v1.5.0
```

Or install the published wheel from the v1.5.0 GitHub Release:

```bash
pip install https://github.com/Mine-FNL/skillmd-lint/releases/download/v1.5.0/skillmd_lint-1.5.0-py3-none-any.whl
```

With the optional LSP server (`skillmd-lsp`, editor diagnostics):

```bash
pipx install "skillmd-lint[lsp] @ git+https://github.com/Mine-FNL/skillmd-lint.git"
```

From a clone, for development:

```bash
git clone https://github.com/Mine-FNL/skillmd-lint.git
cd skillmd-lint
python -m pip install -e ".[dev]"
```

> **Why no `pip install skillmd-lint`?** The PyPI project does not exist yet.
> [`scripts/publish.sh`](scripts/publish.sh) builds and uploads it locally once a
> PyPI token is set (`TWINE_PASSWORD`); until then the git URLs above are the
> supported install path.

## Use

```bash
# Lint a single skill folder.
skillmd-lint path/to/skill/

# Lint many skills in one go.
skillmd-lint skills/*/

# JSON output for CI / pre-commit hooks.
skillmd-lint --format json path/to/skill/

# Strict mode: warnings become errors.
skillmd-lint --strict path/to/skill/

# Run the published JSON Schema on top of the rule engine.
skillmd-lint --schema path/to/skill/

# Print the full rule table.
skillmd-lint --list-rules
```

Exit code: **0** when all rules pass (warnings allowed); **1** on any error.

## Why

`SKILL.md` is the open standard for modular AI expertise. A skill is a folder
with `SKILL.md` at the root, plus optional `scripts/`, `references/`, `assets/`,
`examples/`. The format is open at [agentskills.io](https://agentskills.io) and
adopted across Claude Code, the Claude API, ChatGPT, OpenAI Codex, and the
broader agent ecosystem.

But the spec is easy to get wrong:

- Name collisions with reserved words (`anthropic`, `claude`, `com1`, …)
- Frontmatter key typos (`desription` instead of `description`)
- Description missing the trigger phrases the agent uses to decide whether to
  load the skill
- Body too short or too long for the model's context budget
- XML tags in the name (forbidden by the spec)
- Description without "do not use when…" — the spec calls for negative triggers
  so skills don't over-fire
- `skill_type` typos or `version` strings that aren't valid semver
- Unicode bidi / zero-width characters hiding in frontmatter (spoofing risk)

`skillmd-lint` checks every one of these — plus a published
[JSON Schema](skillmd_frontmatter.schema.json) — and exits non-zero when
something is wrong, so you can wire it into pre-commit or CI in 30 seconds.

**34 rules** (11 errors + 23 warnings), **324 tests** at **100% line + branch
coverage**, and **zero runtime dependencies** beyond PyYAML.

## Skill gallery

The `examples/` directory ships a curated gallery of **15** reference
`SKILL.md` files that all pass `skillmd-lint --strict --schema` with
**zero findings**. Use them as starting points when authoring your own
skill, or as a regression suite — [`examples/run_lint.sh`](examples/run_lint.sh)
walks every skill and exits non-zero on any finding. See
[`examples/README.md`](examples/README.md) for the index and one-line
descriptions.

The gallery covers a range of skill shapes: a `specialist` (api-pagination),
a `domain-expert` (postgres-migrations), a `workflow` (git-bisect-bugs),
and a `hybrid` meta-skill (skillmd-authoring).

## Rules

### Errors (block CI)

| Code    | Rule                                          |
|---------|-----------------------------------------------|
| `E001`  | `SKILL.md` file not found at folder root      |
| `E002`  | frontmatter is missing or not valid YAML      |
| `E003`  | `name` missing or empty                        |
| `E004`  | `name` not lowercase kebab-case               |
| `E005`  | `name` collides with a reserved word           |
| `E006`  | `name` exceeds 64 characters                   |
| `E007`  | `description` missing or empty                 |
| `E008`  | `description` exceeds 1024 characters          |
| `E009`  | `description` contains XML tags                |
| `E010`  | `tags` list contains duplicates                |
| `E011`  | `version` is not a string                      |

### Warnings (don't block unless `--strict`)

| Code    | Rule                                                       |
|---------|------------------------------------------------------------|
| `W001`  | description missing positive trigger phrase                |
| `W002`  | description missing negative trigger                       |
| `W003`  | body has fewer than 20 lines                               |
| `W004`  | body exceeds 200 lines                                     |
| `W005`  | no `## When to use` section in body                        |
| `W006`  | no concrete examples in body                               |
| `W007`  | `skills/` subfolder has no `SKILL.md`                      |
| `W008`  | frontmatter key looks like a typo                          |
| `W009`  | `skill_type` is not a recognised value                     |
| `W010`  | `version` is not valid semver                              |
| `W011`  | `token_budget` is not a positive integer                   |
| `W012`  | no `## Pitfalls to avoid` section in body                  |
| `W013`  | tag is not lowercase kebab-case                            |
| `W014`  | frontmatter uses tab indentation                           |
| `W015`  | description contains placeholder text                      |
| `W016`  | body contains raw HTML tags                                |
| `W017`  | `name` has leading or trailing hyphen                      |
| `W018`  | description starts with redundant prefix                   |
| `W019`  | `tags` count is outside the 1-10 range                     |
| `W020`  | `version_notes` doesn't reference current version          |
| `W021`  | `base_skill` references unknown skill                      |
| `W022`  | `## Examples` lacks concrete input/output                  |
| `W023`  | frontmatter contains Unicode bidi or zero-width characters (spoofing risk) |

All rules and their rationale are documented in [`RULES.md`](RULES.md).
The full machine-readable rule table is available via `skillmd-lint --list-rules`.

## JSON Schema

The repo ships a published [JSON Schema 2020-12](skillmd_frontmatter.schema.json)
for the SKILL.md frontmatter block. It is bundled into the wheel as
`skillmd_lint/schema.json` and exposed via the Python API:

```python
from skillmd_lint import get_schema, validate_frontmatter

print(get_schema()["properties"]["name"])  # → { "type": "string", ... }
print(
    validate_frontmatter({"name": "Bad"})
)  # → ['$.description: missing required key 'description'']
```

The same schema is exposed on the CLI via `--schema`:

```bash
skillmd-lint --schema path/to/skill/
```

Schema findings are reported with codes `S001`..`S999` so they don't collide
with rule codes (`E001`..`E011`, `W001`..`W023`).

## CI integration

`.github/workflows/lint.yml`:

```yaml
name: skill-lint
on: [push, pull_request]
jobs:
  lint:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: Mine-FNL/skillmd-lint-action@v1
        with:
          path: skills/
          strict: "true"
```

Or, equivalently, with the Python CLI:

```yaml
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
      - run: pip install "skillmd-lint @ git+https://github.com/Mine-FNL/skillmd-lint.git@v1.5.0"
      - run: skillmd-lint --strict skills/
```

## Pre-commit

`.pre-commit-config.yaml`:

```yaml
repos:
  - repo: https://github.com/Mine-FNL/skillmd-lint
    # Tags up to v1.4.0 ship a hook that pins a PyPI dependency that does not
    # exist yet, so point at `main` (or a SHA from main) until the next tag.
    rev: main
    hooks:
      - id: skillmd-lint
        args: ["--strict"]
```

## Output formats

```bash
# Default: human-readable
skillmd-lint path/to/skill/

# JSON, one object per file
skillmd-lint --format json path/to/skill/ | jq

# GitHub Actions annotation format
skillmd-lint --format github path/to/skill/

# Add JSON Schema validation on top of either format
skillmd-lint --format json --schema path/to/skill/
```

## Python API

```python
from skillmd_lint import lint_file, lint_text, validate_frontmatter, get_schema

result = lint_file("path/to/SKILL.md")
if not result.passed:
    for finding in result.errors:
        print(finding.code, finding.message)

# Schema validation (returns a list of human-readable violation strings).
violations = validate_frontmatter({"name": "my-skill"})
```

## Cross-platform

Pure-Python (only depends on `PyYAML`). `skillmd-lint` handles CRLF, LF, and CR
line endings transparently and strips a leading BOM if present. See
`tests/test_cross_platform.py` for the full test matrix.

Verified on:

- macOS (Apple Silicon), Python 3.14 — CI runs on a self-hosted runner on the maintainer's Mac
- Linux (Ubuntu) across Python 3.10–3.13 — verified on the earlier GitHub-hosted CI runs

## Related

- **[Mine-FNL/LLM-Skill-Factory-Tool](https://github.com/Mine-FNL/LLM-Skill-Factory-Tool)** — the authoring tool that produces SKILL.md files. Use it to author + validate + measure skill lift.
- **[Mine-FNL/skillmd-lint-action](https://github.com/Mine-FNL/skillmd-lint-action)** — the official composite GitHub Action wrapping this CLI.
- **[Mine-FNL/skillmd-lint-vscode](https://github.com/Mine-FNL/skillmd-lint-vscode)** — the VS Code extension: live diagnostics on SKILL.md open/save, status-bar tally and quick fixes.
- **[agentskills.io](https://agentskills.io)** — the open SKILL.md spec.

## License

MIT — see [LICENSE](LICENSE).

## Contributing

Bug reports, feature requests, and pull requests are welcome. See
[`CONTRIBUTING.md`](CONTRIBUTING.md) for the workflow, the rule-engine
contribution guide, and the acceptance bar. By participating, you agree
to abide by the [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

## Security

Found a security vulnerability? Please disclose privately — see
[`SECURITY.md`](SECURITY.md) for the reporting channel and supported
versions.

## Maintainers

Built and maintained by [Mine-FNL](https://github.com/Mine-FNL). If
this project is useful to you, ⭐ [star the repo](https://github.com/Mine-FNL/skillmd-lint)
or contribute a rule — see [`CONTRIBUTING.md`](CONTRIBUTING.md).

## More from Mine-FNL

Other public, MIT-licensed projects from [Mine-FNL](https://github.com/Mine-FNL):

- **[skillmd-lint-action](https://github.com/Mine-FNL/skillmd-lint-action)** — the official GitHub Action for skillmd-lint: lints every `SKILL.md` in CI before it reaches `main`.
- **[skillmd-lint-vscode](https://github.com/Mine-FNL/skillmd-lint-vscode)** — VS Code extension that runs the real skillmd-lint CLI as you type, with findings in the Problems panel and a live status-bar tally.
- **[LLM-Skill-Factory-Tool](https://github.com/Mine-FNL/LLM-Skill-Factory-Tool)** — author, evaluate and run `SKILL.md` files end-to-end: Streamlit UI + CLI, with an offline eval harness that measures base model vs. base + skill.
- **[ticklab](https://github.com/Mine-FNL/ticklab)** — backtest and risk-analyse Uniswap V3 concentrated-liquidity LP strategies against real market data; no API keys, no signup.
- **[qstocks-filing-tool](https://github.com/Mine-FNL/qstocks-filing-tool)** — jurisdiction-agnostic PDF → lossless filing JSON with math-identity gates and stable SHA-256 text fingerprints.
- **[firm-bot](https://github.com/Mine-FNL/firm-bot)** — multi-tenant, local-first RAG chatbot for professional services firms: every factual claim must carry a `[file:page]` citation. Runs on Ollama.
- **[staylocal](https://github.com/Mine-FNL/staylocal)** — open-book extraction benchmark: 140 rows across seven subsets and four difficulty levels, with a dependency-free scorer.
- **[clinchflow-launchpad](https://github.com/Mine-FNL/clinchflow-launchpad)** — BD AI: multi-tenant outreach + onboarding for SaaS teams — cold-email sequences that pause on reply, bounce or unsubscribe. Next.js 16 + Supabase + Resend.
- **[scoop-bucket](https://github.com/Mine-FNL/scoop-bucket)** — Scoop bucket for Mine-FNL tools: `scoop bucket add Mine-FNL https://github.com/Mine-FNL/scoop-bucket` installs skillmd-lint on Windows.
