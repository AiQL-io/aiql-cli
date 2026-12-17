# aiql

The official command-line interface for [AiQL](https://aiql.io) — ask your workspace’s knowledge, run the assistant, manage sources, and script the AiQL API from your terminal.

Releases are published here. The CLI is built from the private `aiql-gateway` workspace (`crates/aiql-cli`); this repository hosts installable binaries, checksums, and install scripts.

## Install

### macOS / Linux

```bash
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/AiQL-io/aiql-cli/releases/latest/download/install.sh | sh
```

The script downloads the matching archive from this repository’s latest GitHub Release, verifies its SHA-256 checksum, and installs `aiql` to `$CARGO_HOME/bin` (default: `~/.cargo/bin`).

Override the install location with `AIQL_INSTALL_DIR`, or pin a tag with `AIQL_VERSION=v0.1.0`.

### Windows (PowerShell)

```powershell
irm https://github.com/AiQL-io/aiql-cli/releases/latest/download/install.ps1 | iex
```

Same flow as above for `x86_64-pc-windows-msvc`, installing `aiql.exe` to `%USERPROFILE%\.cargo\bin` by default.

### cargo-dist installers

Each release also includes cargo-dist’s installers (they install the tagged version that produced them):

```bash
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/AiQL-io/aiql-cli/releases/latest/download/aiql-cli-installer.sh | sh
```

```powershell
irm https://github.com/AiQL-io/aiql-cli/releases/latest/download/aiql-cli-installer.ps1 | iex
```

### Supported platforms

| OS | Architecture | Target |
| --- | --- | --- |
| macOS | Apple Silicon | `aarch64-apple-darwin` |
| macOS | Intel | `x86_64-apple-darwin` |
| Linux | x86_64 | `x86_64-unknown-linux-gnu` |
| Linux | ARM64 | `aarch64-unknown-linux-gnu` |
| Windows | x86_64 | `x86_64-pc-windows-msvc` |

## Update

```bash
aiql update          # install the latest release
aiql update --check  # report whether an update is available
aiql update --version v0.1.0
```

`aiql update` fetches release metadata from this repository, downloads the archive for your platform, verifies the SHA-256 checksum, and replaces the running binary in place.

## Quickstart

```bash
aiql login
aiql whoami
aiql workspaces list
aiql workspaces use <workspace_id>
aiql add path/to/file.pdf --wait
aiql ask "What is in our Q3 plan?"
aiql search "keyword"
aiql chat
```

Useful extras:

```bash
aiql keys create --name ci --scope knowledge:read --bind
aiql api GET /me
aiql version
aiql --help
```

Set `AIQL_API_URL` only when pointing at a non-production gateway. The CLI’s default API base is unchanged by this release packaging.

## SDKs

Prefer a library over the CLI? Official SDKs:

| Language | Repository |
| --- | --- |
| TypeScript / JavaScript | [AiQL-io/aiql-typescript](https://github.com/AiQL-io/aiql-typescript) |
| Python | [AiQL-io/aiql-python](https://github.com/AiQL-io/aiql-python) |
| React | [AiQL-io/aiql-react](https://github.com/AiQL-io/aiql-react) |

## How releases are cut

1. In `AiQL-io/aiql-gateway`, bump the workspace version if needed and push a SemVer tag such as `v0.1.0`.
2. The `Release` GitHub Action (cargo-dist) builds archives, checksums, and installers for every supported target.
3. Artifacts are published to **this** repository’s GitHub Releases (`AiQL-io/aiql-cli`) using the `CLI_RELEASE_TOKEN` secret.
4. The same workflow syncs `README.md`, `install.sh`, and `install.ps1` from `release/aiql-cli/` in the gateway repo onto this repo’s default branch (and attaches the install scripts to the release).

Tag convention: `vMAJOR.MINOR.PATCH` (optional prerelease suffix), for example `v0.1.0` or `v0.2.0-rc.1`.

## License

Proprietary — see AiQL terms. Binary redistribution via these GitHub Releases is provided for installing and updating the `aiql` CLI.
