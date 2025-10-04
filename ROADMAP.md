# Roadmap

Evolution of the toolbox from secret management to AI-powered automation workflows.

## Vision

Build a modular toolkit for:
1. **Local LLM workflows** - Run, monitor, and benchmark models efficiently
2. **AI agent automation** - Leverage claude-agent-sdk for intelligent file processing
3. **Knowledge extraction** - Turn raw data (videos, docs, code) into structured insights
4. **Staying organized** - AI-powered file management and documentation

## Guiding Principles

- **Don't reinvent the wheel** - Wrap existing OSS tools with thin, opinionated interfaces
- **Modular by design** - Each tool usable standalone or composed into workflows
- **Documentation first** - Every script thoroughly documented with examples
- **Progressive complexity** - Start simple, add advanced features as needed

---

## Phase 0: Foundation & Quality (HIGHEST PRIORITY)

### Toolbox CI/CD - Automated Validation
**Status:** Planned
**Priority:** HIGHEST - Foundation for everything else

**What:**
Continuous Integration for the toolbox itself to ensure all scripts, templates, and documentation remain valid and functional.

**Why:**
Before building complex tools, ensure the foundation is solid. Catch errors early, maintain quality, prevent broken scripts from being committed.

**What It Checks:**

1. **Shell Script Validation**
   - `shellcheck` on all `*.sh` files
   - Catches common shell scripting errors
   - Enforces best practices

2. **Executable Permissions**
   - Verify all scripts in `bin/` are executable (`chmod +x`)
   - Prevent "permission denied" issues

3. **Template Syntax Validation**
   - YAML/JSON files are syntactically valid
   - Template files can be parsed
   - Catch typos before copying to projects

4. **Python Linting** (when Python scripts exist)
   - `ruff` for linting
   - `mypy` for type checking
   - Enforce consistent code style

5. **Documentation Quality**
   - Markdown linting (formatting consistency)
   - Check internal links aren't broken (README ↔ ROADMAP)
   - Optional: Spellcheck for docs

6. **Integration Tests** (optional)
   - Source shell helpers in test shell
   - Verify functions are defined and callable
   - Test Bitwarden helper functions (mocked)

**Tech Stack:**
- **GitHub Actions** (`.github/workflows/ci.yml`)
- `shellcheck` - Shell script linting
- `yamllint` - YAML validation
- `ruff` + `mypy` - Python quality
- `markdown-link-check` - Verify links
- Optional: `bats` (Bash Automated Testing System) for shell tests

**Implementation:**
```yaml
# .github/workflows/ci.yml
name: Toolbox CI

on: [push, pull_request]

jobs:
  validate-shell:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: ShellCheck
        run: |
          sudo apt-get install shellcheck
          find . -name "*.sh" -exec shellcheck {} +

      - name: Check bin/ executables
        run: |
          for f in bin/*; do
            [ -f "$f" ] && [ ! -x "$f" ] && echo "ERROR: $f not executable" && exit 1
          done
          echo "All bin/ scripts are executable"

  validate-templates:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Validate YAML
        run: |
          pip install yamllint
          find templates/ config/ -name "*.yaml" -o -name "*.yml" | xargs yamllint

      - name: Validate JSON
        run: |
          find config/ templates/ -name "*.json" 2>/dev/null | \
            xargs -I {} python3 -c "import json; json.load(open('{}'))" || true

  validate-python:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.13'

      - name: Install tools
        run: pip install ruff mypy

      - name: Lint with ruff
        run: ruff check bin/ lib/ || true

      - name: Type check with mypy
        run: mypy bin/ lib/ || true

  validate-docs:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Check markdown links
        uses: gaurav-nelson/github-action-markdown-link-check@v1

      - name: Markdown lint
        uses: articulate/actions-markdownlint@v1
```

**Open Questions:**
- Run CI on macOS runner to test macOS-specific scripts?
- Add badge to README showing CI status?
- Enforce CI passing before merge (branch protection)?

---

### Project Templates - Reusable Scaffolding
**Status:** Planned
**Priority:** HIGHEST - Accelerate all future projects

**What:**
Battle-tested templates for common project needs. Copy into any project for instant setup.

**Why:**
Stop reinventing CI/linting/Docker setup for every project. Centralize best practices, maintain once, reuse everywhere.

**Templates to Create:**

#### **1. GitHub Workflows** (`templates/github-workflows/`)

**`python-ci.yml`** - Python project CI/CD
```yaml
# Test matrix: Python 3.11, 3.12, 3.13
# Steps: install deps → ruff lint → mypy → pytest → coverage
# Optional: publish to PyPI on release tags
```

**`rust-ci.yml`** - Rust project CI/CD (when learning Rust)
```yaml
# Steps: cargo fmt check → clippy → test → build
# Cache cargo dependencies
```

**`docker-build.yml`** - Build and push Docker images
```yaml
# Build multi-arch (amd64, arm64)
# Push to GitHub Container Registry or Docker Hub
# Tag: latest, git SHA, semver from tags
```

**`codeowners-check.yml`** - Verify CODEOWNERS file is valid
```yaml
# Ensure all files have owners
# Useful for team projects
```

#### **2. Pre-commit Hooks** (`templates/pre-commit/`)

**`.pre-commit-config.yaml`** - Standard Python hooks
```yaml
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    hooks:
      - id: ruff
      - id: ruff-format
  - repo: https://github.com/pre-commit/mirrors-mypy
    hooks:
      - id: mypy
  # + trailing whitespace, end-of-file, yaml check, etc.
```

#### **3. Testing** (`templates/pytest/`)

**`pytest.ini`** - Pytest configuration
```ini
[pytest]
testpaths = tests
python_files = test_*.py
python_functions = test_*
addopts =
    --cov
    --cov-report=term-missing
    --cov-report=html
```

**`conftest.py`** - Common fixtures
```python
# Standard fixtures for temp dirs, mocking, etc.
```

#### **4. Docker** (`templates/docker/`)

**`Dockerfile.python`** - Optimized Python container
```dockerfile
# Multi-stage build
# UV for fast dependency installation
# Non-root user
# Minimal final image
```

**`docker-compose.dev.yml`** - Local development setup
```yaml
# App service + PostgreSQL + Redis
# Volume mounts for hot reload
# Environment from .env file
```

**`.dockerignore`** - Exclude unnecessary files
```
.git
.venv
__pycache__
*.pyc
.env
```

#### **5. Python Project Setup** (`templates/python/`)

**`pyproject.toml`** - Modern Python project config
```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
# ... standard metadata

[tool.ruff]
# ... linting rules

[tool.mypy]
# ... type checking config
```

**`.python-version`** - pyenv/uv version pin
```
3.13.7
```

#### **6. Justfile Templates** (`templates/justfile/`)

**`justfile.python`** - Common Python dev tasks
```just
# Default task list
default:
    @just --list

# Install dependencies
install:
    uv pip install -r requirements.txt

# Run tests
test:
    pytest

# Lint and format
lint:
    ruff check .
    ruff format .

# Type check
typecheck:
    mypy .

# Run all checks (CI simulation)
ci: lint typecheck test
```

**Usage:**
```bash
# Copy Justfile template to project
cp $TOOLBOX/templates/justfile/justfile.python ./justfile

# Run tasks
just install
just ci
```

#### **7. Documentation** (`templates/docs/`)

**`README.template.md`** - Standard project README structure
```markdown
# Project Name

Description

## Features
## Installation
## Usage
## Development
## License
```

**`CONTRIBUTING.md`** - Contribution guidelines
**`CODE_OF_CONDUCT.md`** - Standard code of conduct

**Implementation:**

Create a `template-init` script:
```bash
#!/usr/bin/env bash
# bin/template-init

# Interactive template installer
# Usage: template-init python-ci
# Copies template, replaces placeholders, git adds

template_type="$1"
template_path="$TOOLBOX/templates/$template_type"

if [ ! -d "$template_path" ]; then
  echo "Unknown template: $template_type"
  echo "Available: python-ci, docker, pre-commit, pytest"
  exit 1
fi

# Copy files, prompt for customization
# Replace {{PROJECT_NAME}}, {{AUTHOR}}, etc.
```

**Open Questions:**
- Should templates have placeholders (`{{PROJECT_NAME}}`) or be literal?
- Create a web UI for browsing templates (GitHub Pages)?
- Version templates separately from toolbox?

---

## Phase 1: LLM Development Tooling

### `llm-stats` - Unified LLM Performance Monitor
**Status:** Planned
**Priority:** High (foundation for local LLM work)

**What:**
Real-time monitoring of local LLM performance metrics focused on what matters:
- Memory pressure (macOS `memory_pressure` levels: green/yellow/red)
- CPU/GPU usage (Metal GPU on Apple Silicon)
- Inference speed (tokens/s, time to first token)
- Active model detection (Ollama vs LM Studio)

**Tech Stack:**
- **Primary:** Wrap `asitop` (https://github.com/tlkh/asitop) - already monitors Apple Silicon
- **Alternative:** Direct `memory_pressure` + `powermetrics` parsing
- Parse Ollama/LM Studio logs for model-specific metrics
- Python `rich` library for TUI formatting

**Why not btop?**
Too crowded, doesn't show memory pressure clearly. This is focused on LLM-specific needs.

**Implementation:**
```bash
llm-stats                    # Live dashboard
llm-stats --snapshot         # One-shot stats
llm-stats --model ollama     # Filter to specific runtime
```

**Open Questions:**
- Persistent dashboard vs one-shot?
- Log metrics over time for analysis?

---

### `model-bench` - Quick LLM Benchmark Tool
**Status:** Planned
**Priority:** Medium

**What:**
Compare local models on speed and optionally quality using standard benchmark prompts.

**Tech Stack:**
- Ollama API / LM Studio API clients
- Standard prompt sets (coding, reasoning, creative writing)
- Optional: `promptfoo` (https://www.promptfoo.dev/) for quality evals
- Results stored in JSON for tracking over time

**OSS to leverage:**
- `ollama-benchmark` community scripts
- `llm-benchmark` (Hugging Face)
- `litellm` for unified API access

**Implementation:**
```bash
model-bench llama3.1:8b qwen2.5:7b --prompt coding
# Outputs comparison table: tokens/s, TTFT, total time

model-bench --all --save results.json
# Benchmark all installed models, save for tracking
```

**Open Questions:**
- Just speed or include quality scoring (needs reference answers)?
- Integrate with `llm-stats` for live metrics during benchmarking?

---

## Phase 2: Video Insights Pipeline (Modular)

### `video-transcribe` - Standalone Transcription Tool
**Status:** Planned
**Priority:** High (enables extract-insights)

**What:**
Transcribe audio + analyze visual content from videos. Modular tool usable in any workflow.

**Components:**
1. **Audio transcription** - `faster-whisper` (https://github.com/SYSTRAN/faster-whisper)
   - Faster than OpenAI Whisper, runs locally
   - Outputs timestamped text in JSON/SRT/VTT

2. **Visual/frame analysis** - Extract keyframes at intervals
   - Use `ffmpeg` for frame extraction
   - Claude Vision API or local `llava` for scene descriptions
   - Output: JSON with timestamps + visual context

**Tech Stack:**
- `faster-whisper` (Python, requires CUDA/Metal support)
- `ffmpeg` (frame extraction)
- `claude-agent-sdk` or local multimodal model (visual analysis)

**Implementation:**
```bash
video-transcribe video.mp4
# Creates: video.transcript.json

video-transcribe video.mp4 --visual --interval 30s
# Adds visual descriptions every 30 seconds

video-transcribe video.mp4 --format srt
# Outputs subtitle file
```

**Output format (JSON):**
```json
{
  "audio": [
    {"start": 0.0, "end": 5.2, "text": "Welcome to this tutorial..."}
  ],
  "visual": [
    {"timestamp": 0, "description": "Python IDE with code visible"}
  ]
}
```

---

### `extract-insights` - AI-Powered Insight Extraction
**Status:** Planned
**Priority:** High

**What:**
Take transcription → apply structured prompts → extract structured insights. Uses claude-agent-sdk.

**Why:**
Stop manually uploading videos to Gemini. Automated, deterministic (via structured prompts), versioned.

**Tech Stack:**
- `claude-agent-sdk` (primary inference)
- Prompt templates in `config/insights-prompts.yaml`
- Output formats: Markdown, JSON, custom

**Implementation:**
```bash
extract-insights video.transcript.json --template tutorial
# Uses tutorial prompt template
# Outputs: video.insights.md

extract-insights video.transcript.json --format json
# Structured output for further processing
```

**Prompt templates** (stored in `config/insights-prompts.yaml`):
- `tutorial` - Extract key concepts, steps, code examples
- `interview` - Summarize main points, quotes, action items
- `research` - Technical concepts, citations, methodology
- `custom` - User-defined via YAML

**Integration:**
```bash
video-transcribe video.mp4 | extract-insights --template tutorial
# Pipeline: video → transcript → insights
```

---

### `video-watch` - Automated Trigger System
**Status:** Planned
**Priority:** Medium (nice-to-have automation)

**What:**
Watch `~/data/videos-downloads/` → auto-trigger transcription + insights extraction.

**Tech Stack:**
- `watchman` (https://facebook.github.io/watchman/) - Facebook's robust file watcher
- Alternative: `entr` (simpler) or macOS Folder Actions

**Implementation:**
```bash
video-watch start ~/data/videos-downloads
# Monitors directory
# New video detected → video-transcribe → extract-insights
# Logs to ~/data/video-insights/YYYY-MM-DD-video-name.md

video-watch stop
# Stop monitoring
```

**Features:**
- Configurable: auto-process or ask for confirmation before expensive API calls
- Retry logic for failures
- Skip already-processed videos (checks for existing `.insights.md`)

**Open Questions:**
- Keep intermediate files (transcripts, keyframes) or cleanup?
- What triggers video downloads? (Browser extension, yt-dlp, other?)

---

## Phase 3: AI-Powered File Management

### `file-organizer` - Intelligent File Organization
**Status:** Planned
**Priority:** Medium

**What:**
Scan messy directories → AI suggests folder structure → auto-organize with approval.

**Why:**
Stay tidy without manual sorting. AI understands file *content*, not just names.

**Tech Stack:**
- `claude-agent-sdk` for decision-making
- File content analysis (text files, metadata for media)
- macOS tags integration (optional)

**Implementation:**
```bash
file-organizer ~/Downloads
# Scans files
# AI: "Found 15 PDFs (research papers), 30 screenshots, 10 videos"
# AI: "Suggested structure: papers/, screenshots/, videos/tutorials/"
# Proceed? [y/n]

file-organizer ~/Downloads --dry-run
# Preview without moving files

file-organizer ~/Downloads --auto
# Skip confirmation (use with caution)
```

**Features:**
- Generate `README.md` in each created folder explaining contents
- Tag files with macOS Finder tags
- Learn from past decisions (store preferences in `~/.config/toolbox/organize-rules.yaml`)

**Bonus: Code Documentation**
```bash
file-organizer ~/projects/my-app --mode docs
# Scans codebase, generates documentation
# Uses claude-agent-sdk to understand code structure
```

---

### `smart-rename` - AI Batch Renaming
**Status:** Planned
**Priority:** Medium

**What:**
Rename files with AI-generated meaningful names based on content.

**Why:**
No more `IMG_1234.jpg` or `Untitled.mp4`. Descriptive names improve findability.

**Tech Stack:**
- `claude-agent-sdk`
- File content/metadata analysis
- Naming convention config (`config/rename-rules.yaml`)

**Implementation:**
```bash
smart-rename ~/data/videos-downloads/*.mp4
# AI analyzes first 30s of each video
# Suggests: "IMG_1234.mp4 → python-tutorial-decorators.mp4"
# Approve all? [y/n/review]

smart-rename *.jpg --convention date-prefix
# Uses config: "2025-10-04-description.jpg"

smart-rename *.py --dry-run
# Preview renames for code files
```

**Naming conventions** (configurable):
```yaml
# config/rename-rules.yaml
conventions:
  date-prefix:
    format: "{date}-{description}.{ext}"
    date_format: "YYYY-MM-DD"
  kebab-case:
    format: "{description}.{ext}"
    transform: lowercase
    separator: "-"
    max_length: 50
```

**Features:**
- Handle duplicates intelligently (append `-1`, `-2` or merge)
- Preserve file creation dates
- Undo last rename operation

---

## Phase 4: Developer Experience

### Shell Helpers (`helpers/shell/`)
**Status:** Planned
**Priority:** Low (nice-to-have conveniences)

**Purpose:**
Common aliases and functions for daily development work.

**Planned files:**
- `git.sh` - Git shortcuts (gst=git status, gco=git checkout, etc.)
- `docker.sh` - Docker helpers (dps=docker ps, dlog=docker logs, etc.)
- `python.sh` - Python env management (auto-activate venv, uv shortcuts)
- `ai.sh` - Quick access to AI tools (claude, ollama wrappers)

**Example snippets:**
```bash
# git.sh
alias gst='git status'
alias gco='git checkout'
alias gp='git push'
gc() { git commit -m "$*"; }  # gc "message" instead of git commit -m "message"

# python.sh
alias pir='pip install -r requirements.txt'
alias uvr='uv pip install -r requirements.txt'
venv() { python3 -m venv .venv && source .venv/bin/activate; }

# ai.sh
ask() { ollama run llama3.1 "$*"; }  # ask "question"
```

---

## Infrastructure & Architecture

### Directory Structure (Planned)
```
toolbox/
├── bin/                          # Executables (in PATH)
│   ├── llm-stats
│   ├── model-bench
│   ├── video-transcribe
│   ├── extract-insights
│   ├── video-watch
│   ├── file-organizer
│   └── smart-rename
├── lib/                          # Reusable Python modules
│   ├── transcription.py          # Whisper wrapper
│   ├── claude_helpers.py         # claude-agent-sdk utilities
│   ├── file_utils.py             # Common file operations
│   └── monitoring.py             # System metrics helpers
├── helpers/
│   ├── ai/
│   │   ├── claude.sh             # claude-agent-sdk shell wrappers
│   │   └── prompts/              # Shared prompt templates
│   ├── direnv/
│   │   └── bitwarden.sh          # (existing)
│   └── shell/
│       ├── git.sh
│       ├── docker.sh
│       ├── python.sh
│       └── ai.sh
├── config/
│   ├── insights-prompts.yaml     # Prompt templates for extract-insights
│   ├── rename-rules.yaml         # Naming conventions for smart-rename
│   └── organize-rules.yaml       # File organization preferences
├── templates/
│   └── envrc/
│       └── bitwarden.envrc       # (existing)
├── tests/                        # Test suite (future)
├── docs/                         # Detailed documentation (future)
├── README.md
├── ROADMAP.md
└── LICENSE
```

---

## Technology Decisions

### Python as Primary Language
**Why:**
- Most proficient language for quick iteration
- Rich ecosystem for AI/ML (claude-agent-sdk, faster-whisper, etc.)
- Easy to document and maintain

**Standards:**
- Python 3.13+
- Type hints throughout
- Virtual environments via `venv` or `uv`

### Rust (Future)
**Status:** Learning phase, TBD for performance-critical tools
**Candidates for Rust rewrites:**
- `video-watch` (file system monitoring)
- `llm-stats` (low-level system metrics)

### OSS Dependencies (Preferred Tools)

**AI & LLM:**
- `claude-agent-sdk` - AI automation (primary)
- `faster-whisper` - Audio transcription
- `llava` - Local multimodal models (alternative to Claude Vision)
- `litellm` - Unified LLM API access
- `promptfoo` - Prompt testing and versioning

**System & Monitoring:**
- `asitop` - Apple Silicon monitoring
- `watchman` - File system watching
- `ffmpeg` - Video/audio processing

**Development:**
- `rich` - Python TUI formatting
- `click` or `typer` - CLI argument parsing
- `pydantic` - Data validation
- `pytest` - Testing

**Utilities:**
- `jq` - JSON processing (already installed)
- `fzf` - Fuzzy finding (already installed)
- `ripgrep` - Fast search (already installed)

---

## Next Steps

### Immediate (Phase 0 - HIGHEST PRIORITY)
1. **Create `.github/workflows/ci.yml`** - Set up toolbox CI/CD
2. **Add shellcheck validation** - Ensure shell scripts are error-free
3. **Create project templates structure** - `templates/github-workflows/`, `templates/pre-commit/`, etc.
4. **Write `python-ci.yml` template** - Reusable Python project CI
5. **Write `template-init` script** - Interactive template installer
6. **Add CI badge to README** - Show build status

### Short-term (Phase 1)
7. **Set up directory structure** (`lib/`, `config/`)
8. **`llm-stats`** - Quick win, leverage `asitop`
9. **`video-transcribe`** - Foundation for insights pipeline

### Medium-term (Phase 2)
10. **`extract-insights`** - Core AI automation with claude-agent-sdk
11. **`video-watch`** - Automate the pipeline

### Long-term (Phase 3+)
12. **`file-organizer`** - High-impact productivity tool
13. **`smart-rename`** - Complement to file-organizer
14. Shell helper libraries
15. Documentation generator for code
16. Learn Rust, rewrite performance-critical tools

---

## Open Questions & Decisions Needed

1. **Logging strategy** - Where to log tool outputs? (`~/.local/share/toolbox/logs/`?)
2. **Error handling** - Retry logic? Graceful degradation?
3. **API cost tracking** - Monitor Claude API usage across tools?
4. **Testing approach** - Unit tests? Integration tests? Fixtures for AI outputs?
5. **Documentation format** - Markdown in `docs/`? Inline docstrings? Both?

---

## Contributing to This Roadmap

Priorities and features will evolve based on:
- Actual usage patterns
- Pain points discovered
- New OSS tools that emerge
- Learning progress (especially Rust)

This is a living document. Update as plans change.
