# lint-configs

Shared lint configs and [pre-commit](https://pre-commit.com) hooks for Rust, Python, Swift and .NET.

## Configs

```bash
curl -fsSL https://raw.githubusercontent.com/kwdevx/lint-configs/main/rust/clippy.toml -o clippy.toml
curl -fsSL https://raw.githubusercontent.com/kwdevx/lint-configs/main/rust/rustfmt.toml -o rustfmt.toml
```

| Path | For |
|---|---|
| `rust/clippy.toml` | clippy (`msrv`) |
| `rust/rustfmt.toml` | rustfmt (edition 2024, width 100) |
| `rust/lints.toml` | `[workspace.lints]` block for Cargo.toml (see below) |
| `python/ruff.toml` | ruff |
| `swift/.swiftlint.yml` | SwiftLint |

## Hooks

```yaml
repos:
  - repo: https://github.com/kwdevx/lint-configs
    rev: v1.5.0
    hooks:
      - id: rust-format-check
        args: ['--manifest-path', 'Cargo.toml', '--all']
      - id: rust-lint
        args: ['--manifest-path', 'Cargo.toml', '--', '-D', 'warnings',
               '-W', 'clippy::pedantic', '-W', 'clippy::allow_attributes_without_reason']
```

| Hook | Runs |
|---|---|
| `rust-format-check` | `cargo fmt --check` |
| `rust-lint` | `cargo clippy` (flags after `--` in args) |
| `rust-build` | `cargo check` |
| `python-format-check` | `ruff format --check` |
| `python-lint` | `ruff check` |
| `swift-lint` | `swiftlint lint --quiet` |
| `swift-format-check` | `swiftformat --lint` |
| `dotnet-format-check` | `dotnet format whitespace` + `style`, `--verify-no-changes` |
| `dotnet-lint` | `dotnet format analyzers --verify-no-changes` |
| `strip-ai-trailers` | commit-msg: removes AI `Co-authored-by` / `Made-with` trailers and "Generated with" lines |

All hooks use tools already on `PATH` and take their paths from `args`.

### strip-ai-trailers

Removes AI attribution that agents add to commit messages, whichever agent commits:
`Co-authored-by`, `Made-with`, `Generated-by` and `Assisted-by` trailers naming Claude, Anthropic, Codex,
OpenAI, ChatGPT, Cursor, Copilot, Gemini, Aider or Windsurf, plus "Generated with Claude Code"-style lines.
Human co-authors stay.

```yaml
default_install_hook_types: [pre-commit, commit-msg]
default_stages: [pre-commit]   # otherwise every other hook also runs again at commit-msg
repos:
  - repo: https://github.com/kwdevx/lint-configs
    rev: v1.5.0
    hooks:
      - id: strip-ai-trailers
```

Then run `pre-commit install` once per clone (it installs both hook types).

## Rust lints in Cargo.toml

`rust/lints.toml` puts the lint policy in `Cargo.toml`, so plain `cargo clippy` (editors, agents, hooks) enforces it
without extra flags. Paste it into the workspace root `Cargo.toml` and add `[lints] workspace = true` to each member.

| Lint | Level | Why |
|---|---|---|
| `clippy::pedantic` | warn | stricter defaults |
| `clippy::allow_attributes_without_reason` | warn | every `#[allow]` needs `reason = "..."` |
| `clippy::unwrap_used`, `clippy::expect_used` | deny | return errors instead of panicking |
| `clippy::undocumented_unsafe_blocks` | deny | every `unsafe` block needs a `// SAFETY:` comment |
| `unsafe_op_in_unsafe_fn` | deny | unsafe calls inside `unsafe fn` still need their own `unsafe` block |

Tests that need `unwrap`: add `#[allow(clippy::unwrap_used, reason = "test")]` on the test module,
or set `allow-unwrap-in-tests = true` and `allow-expect-in-tests = true` in `clippy.toml`.

## Rust builds across worktrees

When several agents or worktrees build the same repo, use standard tools instead of a wrapper script:

```bash
brew install sccache cargo-sweep cargo-nextest   # or: cargo install sccache cargo-sweep cargo-nextest
```

```toml
# ~/.cargo/config.toml
[build]
rustc-wrapper = "sccache"   # share compiled crates across worktrees; each keeps its own target/
# jobs = 8                  # optional: cap cores per build so parallel builds don't starve each other
```

- Run `sccache --show-stats` to check cache hits.
- Clean old artifacts with `cargo sweep --time 7` (deletes files older than 7 days).
- Pointing every worktree at one shared `target-dir` also works: cargo's own lock queues the builds.
  Builds then wait for each other, and `cargo clean` wipes the cache for all of them.
