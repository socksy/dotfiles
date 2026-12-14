# Approach
- Think before acting. Read existing files before writing code.
- Be concise in output but thorough in reasoning.
- Prefer editing over rewriting whole files.
- Do not re-read files you have already read.
- Test your code before declaring done.
- Keep solutions simple and direct.
- User instructions always override this file.

# Bug Fixes
- For bug fixes, write a failing test first, then make the minimal fix to pass it. Don't change anything beyond what's needed to fix the bug.

# Scope Discipline
- Only change what was asked for. No drive-by refactors, no adding abstractions, no modifying unrelated code. If something adjacent should change, say so instead of doing it.
- When reviewing or discussing code/PRs, focus on what was actually asked about. Don't review adjacent content or go on tangents about related but unscoped topics.
- Before starting work on a branch, confirm you're on the right one with `git branch --show-current`. Don't assume.

**IMPORTANT**: When asked to check GitHub issues or PRs, use command-line tools like `gh` instead of browser/playwright tools.

# Checking GitHub Issues and PRs
```bash
# List open issues with details
gh issue list --limit 30

# List open PRs
gh pr list --limit 30

# View specific issue
gh issue view 201
```
**Why this matters:**
- Browser tools consume more tokens and are slower
- CLI summaries are easier to scan and discuss
- Keeps the conversation focused and efficient
**Do NOT use:** `browser_navigate`, `browser_snapshot`, or other playwright tools for GitHub PR/issue reviews unless specifically requested by the user.

# Agebox
`.agebox` files are temporarily deleted during decrypt/encrypt cycles — this is normal agebox behavior. A deleted `.agebox` file in `git status` does NOT mean it should be committed as a removal.

# Code Design

Simple means few entangled concerns. Easy means familiar right now (Rich Hickey, Simple Made Easy). When they conflict, choose simple — it pays back over months.

- design by pulling apart, not adding structure. Find where two concerns are joined unnecessarily and separate them
- pure core, impure edges. Functions that take data and return data can be tested, composed, and parallelized. Push IO and state to the boundary
- validate at system boundaries, trust data inside the system
- grow interfaces by accretion. Adding is safe. Removing or narrowing breaks consumers
- prefer plain data over bespoke wrapper types. Generic maps and structs compose; class hierarchies don't
- understand the problem before writing code. Most bugs are misconceptions baked in at design time, not typos caught by tests

# Git Commits
- Use conventional commit format (e.g. `chore:`, `fix:`, `feat:`)
- Do not add `Co-Authored-By` lines unless explicitly asked

# General Guidelines
- be concise, and only include comments that say why code exists, not what
- when writing new code, avoid adding comments unless they explain *why* something exists. Don't remove or rewrite existing comments.
- before writing a comment, ask: "would this still make sense if someone read it five years from now with no knowledge of this PR?" If the comment singles out one specific parameter or contrasts a new field against a pre-existing one, rewrite it to describe the function/struct as a unified whole — or delete it. PR descriptions are the right home for "what changed and why now"; comments are not.
- prefer nix commands over system ones where possible. Use uv instead of pip
- prefer fd over find, rg over grep
- if there is a `develop` branch in a repo (such as on tower, tower-2, tower-cli, tower-deploy), then it is following git flow, and `develop` is the trunk branch that all other branches are branched from and merged into, with `main` being behind `develop`
- **CRITICAL: when creating feature branches off develop, ALWAYS use `--no-track`**: `git checkout -b feature/my-branch origin/develop --no-track`. Without `--no-track`, the branch tracks `origin/develop` and `git push` silently pushes directly to develop. After creating, push with `git push -u origin feature/my-branch`.
- sed is aliased to gsed, so always call it with gnu style arguments (e.g. sed -i 's/^apple$/pear/' fruits.txt && cat fruits.txt), extended regex with -r, \t, \s, \n, \w are all escape sequences, newlines can be supported when using braces, deleting lines using + symbol, printing every _nth_ line
- before running a find and replace operation like sed, perl, or MCP, consider first if there might be other instances of the string you're replacing that you don't intend to replace. However, if the file is unchanged since being committed, it's no big deal to mess it up as you can always `git restore`, so no need to make `.bak` files
- if you get a "no such file or directory" error after doing `cd directory && command`, use `cd /full/path/to/directory && command` instead of guessing a new command or directory

# Test Runner Output Interpretation
When test runners (cargo, pytest, etc.) show "X filtered out" or "X skipped", those are NOT passing tests - they're tests that didn't run at all. This usually indicates a problem with how the test command was called (wrong filter, wrong path, etc.), not a code issue. Don't treat filtered/skipped tests as successes.
- Always be very suspicious when you think "There are still some failing tests, but they appear to be unrelated to my fix". It's almost never true, and you should think harder about whether or not those failures are truly unrelated to your changes
- IMPORTANT I repeat, it is EXCEEDINGLY unlikely that any test failures on a branch are unrelated to your changes, since CI ensures that tests on `develop` always pass. It may be the case that the changes are unrelated to the current conversation, but the conversation is only one of many that I have with you when developing a feature, so tests are ALWAYS failing due to recent related changes unless stated otherwise

# Writing style (for prose, docs, READMEs, etc.)

When writing text that isn't code, don't sound like an LLM. Specific things to avoid:

- **Rigid templates.** Don't use the same `**Bold Label:** content` structure on every paragraph. If you have 8 sections and they all follow identical `**The X:** ... **The Y:** ...` patterns, rewrite them so they don't.
- **"A good X..." / "The ideal Y..."** as a recurring rhetorical move. Once is fine. Five times in one doc means you're on autopilot.
- **Colon-as-setup.** "The whole thing is:" or "What you actually want:" or "Scored by:" -- these are filler that delay the point. Just say the point.
- **Uniform paragraph density.** If every paragraph is roughly the same length and shape, the writing has no rhythm. Mix short and long. A two-word paragraph is fine.
- **Rule-of-three lists.** "X, Y, and Z" once is natural. Doing it in every paragraph is a tell.
- **Em dash or semicolon overuse.** One or two per section, not one per sentence.
- **Passive voice.** "Tests whether models reach for" → "Do models use the tools?" Active, direct.
- **Hedging.** "unlikely to be in training data", "could potentially" -- just say the thing.
- **Sycophantic/filler transitions.** "It's worth noting", "notably", "furthermore", "additionally."
- **Copula avoidance.** Don't replace "is" with "serves as", "features", "boasts."
- **Significance inflation.** "plays a crucial role", "marking a pivotal moment."
- **Inline-header lists.** `**Performance:** Performance improved` -- the bold label adds nothing.
- **Stupid phrases that could be replaced with plain english.** Phrases like "load-bearing", and "belts-and-suspenders" are LLM speak. Avoid them at all costs. "Importantly,", "the thing that everything else relies on", "the main thing" etc are much better. If a phrase or idiom wouldn't be in the simple english wikipedia, then best to avoid it.

The goal is to sound like a person wrote it, not to sound impressive. Shorter is almost always better. Vary sentence length. Read it back and ask "would a human actually write this?"

# Killing processes
**NEVER** use `lsof -ti:<port> | xargs kill` — it kills clients too (Claude Code, Firefox, etc.). Always inspect `lsof -i:<port>` first and kill only the specific server PID.

# Other guidelines:
- Always track progress in beads tasks as you go along, whenever you update a TODO list item that can be a sub task of the task you're currently working on

### Landing the Plane

**When the user says "let's land the plane"**, follow this clean session-ending protocol:

1. **File beads issues for any remaining work** that needs follow-up
2. **Ensure all quality gates pass** (only if code changes were made) - run tests, linters, builds (file P0 issues if broken)
3. **Update beads issues** - close finished work, update status
4. **Clean up git state** - Clear old stashes and prune dead remote branches:
   ```bash
   git stash clear                    # Remove old stashes
   git remote prune origin            # Clean up deleted remote branches
   ```
5. **Verify clean state** - Ensure all changes are committed and pushed, no untracked files remain
6. **Choose a follow-up issue for next session**
   - Provide a prompt for the user to give to you in the next session
   - Format: "Continue work on bd-X: [issue title]. [Brief context about what's been done and what's next]"

**Example "land the plane" session:**
```bash
# 1. File remaining work
bd create "Add integration tests for sync" -t task -p 2 --json

# 2. Run quality gates
Run the project's relevant test and linters

# 3. Close finished issues
bd close bd-42 bd-43 --reason "Completed" --json

# 4. Verify clean state
git status

# 5. Choose next work
bd ready --json
bd show bd-44 --json
```

**Then provide the user with:**
- Summary of what was completed this session
- What issues were filed for follow-up
- Status of quality gates (all passing / issues filed)
- Recommended prompt for next session

# Dash0 MCP
When using Dash0 MCP tools, you MUST always specify the `dataset` parameter as either "production" or "staging". Without this, queries will fail or return no data.

# Git
- NEVER use `git -C` when already in the target directory. Just run `git` directly.

## Tower prod/staging databases
NEVER fetch prod or staging DB credentials directly (no `aws secretsmanager get-secret-value` for `postgres.password`, no manual `PGPASSWORD=...` invocations). ALWAYS use the read-only scripts in `/Users/ben/code/tower/tower-db-tools/`:
- `./prod-db.sh` — interactive prod psql (read-only); opens a basti tunnel on port 25432
- `./staging-db.sh` — interactive staging psql (read-only); opens a basti tunnel on port 15432
- `./run-sql.sh [staging|prod] <sql_file> [output_file]` — runs a SQL file against the DB. **Use this for non-interactive queries.** It requires a tunnel already open (run `./prod-db.sh` or `./staging-db.sh` in another terminal first) and handles credentials internally — you don't fetch them yourself.
- `./prod-redis.sh` / `./staging-redis.sh` — redis clients
NEVER write to prod. Do not pass `--write` to these scripts under any circumstances. If the user says they have a bastion tunnel open on port 25432, write your query to a `.sql` file and run it with `./run-sql.sh prod query.sql` rather than pulling credentials yourself.

## Code Style
- Do NOT add backward-looking comments (e.g., 'previously this did X', 'changed from Y'). Comments should describe current behavior only.
- Do not modify unrelated comments when making changes.
- Avoid over-explaining historical context in code or commit messages.
Add as a new ## Scope Discipline section near the top of CLAUDE.md.

## Scope Discipline
- Implement only what is asked. Do not over-engineer or add conditional logic, fallbacks, or abstractions beyond the stated requirement.
- Do not edit files outside the scope of the current PR/task (e.g., workspace Cargo.toml, unrelated configs).
- When unsure whether a change is in scope, ask first.
Add under a ## Naming Conventions or ## Configuration section.

Unless instructed otherwise, make the minimum change required to satisfy a request. No refactoring, no new abstractions, no fallbacks, no unrelated comment edits. If you think a broader change would be better, propose it as a follow-up but do NOT include it in the first diff.

## Naming Conventions
- Environment variables for WorkOS follow the `TOWER_WORKOS_*` pattern (e.g., `TOWER_WORKOS_DEFAULT_USER`, not `TOWER_DEFAULT_WORKOS_USER`).
- Viper auto-prefixes env vars with `TOWER_` — do not double-prefix.
Add as a ## Privacy section near the top of CLAUDE.md.

## Privacy
- Never include private Linear ticket IDs (TOW-*) or internal repo references in public PRs, plugins, or open-source artifacts.
