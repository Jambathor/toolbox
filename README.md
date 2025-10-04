# Toolbox

Personal development utilities and AI workflow automation scripts. Built for Python-focused development with plans to expand into Rust and AI agent workflows.

## Philosophy

**Modular, reusable, documented.** Every tool should:
- Do one thing well
- Be usable standalone or as part of a larger workflow
- Leverage existing OSS tools instead of reinventing the wheel
- Be well-documented with clear examples

## What's Inside (Currently)

### Secret Management
**`helpers/direnv/bitwarden.sh`**
- Shell functions to fetch custom fields from Bitwarden items via CLI
- Automatically manages Bitwarden CLI session tokens
- Functions: `_bw_ensure_session()`, `bw_field()`

**`templates/envrc/bitwarden.envrc`**
- Template for project `.envrc` files
- Pulls secrets from Bitwarden at runtime instead of hardcoding in `.env`
- Includes guard rails to fail fast if required secrets are missing

## File Structure

```
toolbox/
├── bin/                          # Executables (added to PATH)
│   └── .gitkeep
├── helpers/
│   ├── direnv/
│   │   └── bitwarden.sh          # Bitwarden CLI helpers
│   └── shell/                    # Shell aliases/functions (auto-loaded)
│       └── .gitkeep
├── templates/
│   └── envrc/
│       └── bitwarden.envrc       # .envrc template for projects
├── LICENSE                       # MIT License
├── README.md                     # This file
└── ROADMAP.md                    # Planned features
```

See [ROADMAP.md](ROADMAP.md) for planned expansion (lib/, config/, docs/ directories).

## Installation

```bash
# Clone to your config directory
git clone git@github.com:Jambathor/toolbox.git ~/.config/toolbox

# Add to your ~/.zshrc (or ~/.bashrc)
export TOOLBOX="$HOME/.config/toolbox"
export PATH="$HOME/.local/bin:$TOOLBOX/bin:$PATH"

# Load shell helpers
for f in "$TOOLBOX/helpers/shell/"*.sh; do
  [ -r "$f" ] && . "$f"
done
```

## Usage Examples

### Secret Management with Bitwarden + direnv

1. **Store secrets in Bitwarden:**
   - Create an item (e.g., "my-project dev")
   - Add custom fields: `API_KEY`, `DATABASE_URL`, etc.

2. **In your project:**
   ```bash
   cp ~/.config/toolbox/templates/envrc/bitwarden.envrc .envrc
   # Edit ITEM_NAME to match your Bitwarden item
   direnv allow
   ```

3. **Access secrets in your shell/scripts:**
   ```bash
   echo $API_KEY  # Pulled from Bitwarden, never in version control
   ```

## Roadmap

This toolbox is evolving to support AI-powered automation workflows. See [ROADMAP.md](ROADMAP.md) for planned features:
- LLM performance monitoring for local models (Ollama, LM Studio)
- Automated video → transcription → insights extraction
- AI-powered file organization and smart renaming
- Modular tools for building agent workflows using claude-agent-sdk

## Tech Stack

- Shell (Bash/Zsh) for system integration
- Bitwarden CLI for secret management
- direnv for environment management
- jq for JSON processing

## Contributing

This is a personal toolbox made public for others to use and adapt. Feel free to:
- Fork and customize for your own needs
- Submit PRs for bug fixes or general improvements
- Open issues for suggestions

## License

MIT - Use freely, modify as needed.
