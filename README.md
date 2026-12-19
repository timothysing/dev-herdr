# dev-herdr

Workstation image for the **Development department**: [Herdr](https://herdr.dev) (the runtime the coding
agents live on) behind a browser terminal ([ttyd](https://github.com/tsl0922/ttyd)), plus Claude Code, Codex,
`gh`, git, Python and Node.

- Deployed by the `kubernetes` repo at `home/dev-herdr` (namespace `dev`), served at `herdr.t1m0.uk` behind
  Cloudflare Access + origin JWT check.
- **Isolated from home infra by design:** no Kubernetes credentials, and a NetworkPolicy allowing internet only.
  Work leaves the department as GitHub pull requests on product repos.
- `$HOME` (`/home/node`) is persistent: repos in `~/projects`, agent logins, Herdr state.
