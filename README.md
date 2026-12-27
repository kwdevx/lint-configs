# lint-configs

Shared lint configs and [pre-commit](https://pre-commit.com) hooks for Rust, Python, Swift.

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
    rev: v1.2.0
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

All hooks use tools already on `PATH` and take their paths from `args`.
