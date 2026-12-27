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
| `python/ruff.toml` | ruff |
| `swift/.swiftlint.yml` | SwiftLint |

## Hooks

```yaml
repos:
  - repo: https://github.com/kwdevx/lint-configs
    rev: v1.3.0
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

All hooks use tools already on `PATH` and take their paths from `args`.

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
