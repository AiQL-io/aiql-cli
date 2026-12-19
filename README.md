<div align="center">
  <a href="https://aiql.tech">
    <img alt="AiQL" src="https://aiql.tech/icon.svg?v=4" width="96" height="96">
  </a>
  <h1>AiQL CLI</h1>
  <p><strong>The official CLI for AiQL</strong> — ask your workspace’s knowledge, run the assistant, manage sources, and script the AiQL API from your terminal.</p>
  <p>
    <a href="https://aiql.tech">Product</a>
    ·
    <a href="https://docs.aiql.io">Docs</a>
    ·
    <a href="https://aiql.io">Enterprise</a>
    ·
    <a href="https://app.aiql.io">Dashboard</a>
    ·
    <a href="https://docs.aiql.io/cli/overview">CLI guide</a>
  </p>
  <p>
    <a href="https://github.com/AiQL-io/aiql-cli/releases"><img alt="Release" src="https://img.shields.io/github/v/release/AiQL-io/aiql-cli?style=for-the-badge&labelColor=000000&color=0A7EA4"></a>
    <a href="https://aiql.tech"><img alt="Product" src="https://img.shields.io/badge/product-aiql.tech-111111?style=for-the-badge&labelColor=000000"></a>
    <a href="https://docs.aiql.io"><img alt="Docs" src="https://img.shields.io/badge/docs-docs.aiql.io-0A7EA4?style=for-the-badge&labelColor=000000"></a>
    <a href="https://aiql.io"><img alt="Enterprise" src="https://img.shields.io/badge/enterprise-aiql.io-2563EB?style=for-the-badge&labelColor=000000"></a>
    <a href="#license"><img alt="License" src="https://img.shields.io/badge/license-Proprietary-lightgrey?style=for-the-badge&labelColor=000000"></a>
  </p>
</div>

Releases are published in this repository. The CLI is built from the private `aiql-gateway` workspace (`crates/aiql-cli`); here you get installable binaries, checksums, and install scripts.

[Product](https://aiql.tech) · [Documentation](https://docs.aiql.io) · [Hire AiQL](https://aiql.io) for large-scale, enterprise, and government delivery

## Install

macOS, Linux, and Windows. Pick one path:

### Homebrew (macOS / Linux)

```bash
brew install aiql-io/tap/aiql
```

### Shell (macOS / Linux)

```bash
curl -fsSL https://aiql.io/install.sh | sh
```

Installs the AiQL CLI (`aiql`) to `~/.local/bin` by default (override with `AIQL_INSTALL_DIR`). The script verifies the SHA-256 checksum and, unless `AIQL_NO_MODIFY_PATH=1`, adds that directory to your shell rc when it is missing from `PATH`. Pin a release with `AIQL_VERSION=v0.1.0`.

### PowerShell (Windows)

```powershell
irm https://aiql.io/install.ps1 | iex
```

Installs the AiQL CLI (`aiql.exe`) to `%LOCALAPPDATA%\aiql\bin` by default and adds that directory to your user `Path` unless `$env:AIQL_NO_MODIFY_PATH = "1"`.

### npm

```bash
npm i -g @aiql.io/cli
```

### Supported platforms

| OS | Architecture | Target |
| --- | --- | --- |
| macOS | Apple Silicon | `aarch64-apple-darwin` |
| macOS | Intel | `x86_64-apple-darwin` |
| Linux | x86_64 | `x86_64-unknown-linux-gnu` |
| Linux | ARM64 | `aarch64-unknown-linux-gnu` |
| Windows | x86_64 | `x86_64-pc-windows-msvc` |

Full install notes: [docs.aiql.io/cli/install](https://docs.aiql.io/cli/install)

## Quick start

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

More detail: [Authentication](https://docs.aiql.io/cli/authentication) · [Commands](https://docs.aiql.io/cli/commands) · [Configuration](https://docs.aiql.io/cli/configuration)

## What you can do

- **Sign in** — `aiql login` (OAuth device flow) or an API key
- **Workspaces & access** — list, use, members, keys, and service accounts
- **Knowledge** — add sources, ask, search, and run graph queries
- **Assistant** — `chat`, `write`, `present`, and related flows
- **Agents** — serve AiQL over MCP (`aiql mcp`) or ACP (`aiql acp`)
- **Any endpoint** — `aiql api`, including `--dry-run` to print `curl`

See the full reference at [docs.aiql.io/cli](https://docs.aiql.io/cli/overview).

## Update

```bash
aiql update          # install the latest release
aiql update --check  # report whether an update is available
aiql update --version v0.1.0
```

`aiql update` fetches release metadata from this repository, downloads the archive for your platform, verifies the SHA-256 checksum, and replaces the running binary in place.

## Documentation

| Goal | Start here |
| --- | --- |
| Product overview | [aiql.tech](https://aiql.tech) |
| Docs home | [docs.aiql.io](https://docs.aiql.io) |
| Install the CLI | [CLI install](https://docs.aiql.io/cli/install) |
| Auth, profiles, env | [Authentication](https://docs.aiql.io/cli/authentication) · [Configuration](https://docs.aiql.io/cli/configuration) |
| Command reference | [Commands](https://docs.aiql.io/cli/commands) |
| HTTP API | [API overview](https://docs.aiql.io/api/overview) · [Quickstart](https://docs.aiql.io/api/quickstart) |
| MCP | [MCP overview](https://docs.aiql.io/mcp/overview) |
| Enterprise & delivery | [aiql.io](https://aiql.io) |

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
4. The same workflow publishes the Homebrew formula to `AiQL-io/homebrew-tap` and the npm package `@aiql.io/cli` when those secrets are configured.
5. The workflow syncs `README.md`, `install.sh`, and `install.ps1` from `release/aiql-cli/` in the gateway repo onto this repo’s default branch (and attaches the install scripts to the release).

Tag convention: `vMAJOR.MINOR.PATCH` (optional prerelease suffix), for example `v0.1.0` or `v0.2.0-rc.1`.

## License

Proprietary — see AiQL terms. Binary redistribution via these GitHub Releases is provided for installing and updating the AiQL CLI.

---

<div align="center">
  <p>
    <a href="https://aiql.tech">aiql.tech</a>
    ·
    <a href="https://docs.aiql.io">docs.aiql.io</a>
    ·
    <a href="https://aiql.io">aiql.io</a>
  </p>
  <p>Ask · search · automate — from your terminal.</p>
</div>
