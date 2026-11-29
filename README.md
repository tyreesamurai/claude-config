# claude-config

My Claude Code setup: Claude helps me **learn**, not do the work for me.

| Piece | What it does | File |
|---|---|---|
| **Mentor** output style (default) | Turns the main Claude into a mentor: writes plans, gives hints on a ladder (question → concept + docs → pseudocode → small generic snippet), links official docs, doesn't edit my code. Saying "just do it" lifts that for one request. | `output-styles/mentor.md` |
| `security-reviewer` agent | Audits for XSS, injection, auth/access control, client-side trust, secrets, WebSockets, and outdated/vulnerable dependencies. Reports and teaches; doesn't change files. | `agents/security-reviewer.md` |
| `best-practices-reviewer` agent | Reviews correctness, design, readability, testing, real performance issues. Ends with one thing to practise. | `agents/best-practices-reviewer.md` |

## Install

Requires `jq` (preinstalled on macOS; `brew install jq` otherwise).

```bash
git clone <this-repo> ~/claude-config
~/claude-config/install.sh
```

The global install **symlinks** the files into `~/.claude/`, so they apply to every project and any
edit in this repo takes effect in the next Claude Code session. Existing files are backed up as
`*.bak-<timestamp>`. It sets `"outputStyle": "Mentor"` in `~/.claude/settings.json` without touching
other settings.

### Per-project install (for sharing with a team / other machines via the project repo)

```bash
~/claude-config/install.sh --project path/to/project
```

Copies the files into `path/to/project/.claude/` (commit those) and sets the output style in
`.claude/settings.local.json` (personal, not committed).

## Using it

- **Plan something:** just describe what you want to build.
- **Security check:** "run the security-reviewer on my latest changes" or `@security-reviewer`.
- **Quality review:** "have the best-practices-reviewer look at the frontend".
- **Mentor off for a while:** choose another output style in settings, or change `outputStyle`
  in `~/.claude/settings.json`.

## Editing

Edit the Markdown files here, start a new session to test, then commit. The frontmatter
`description` of each agent decides when Claude calls it on its own, so keep it specific.
