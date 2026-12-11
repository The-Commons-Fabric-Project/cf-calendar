## VSCode Devcontainer Config Files

This folder contains the necessary configs for running this project in a devcontainer. Devcontainers offer an isolated environment from your host computer, analogous to a virtual machine. This lets you use fresh installs of any operating system you choose, and keeps whatever you do/run/install separate from your host environment. 

** TODO: Add instructions on getting devcontainers up and running on both Linux and Windows (WSL) hosts. **

For more info see the (Devcontainer documentation)[https://code.visualstudio.com/docs/devcontainers/containers]

### Volumes

The repo is bind-mounted at `/workspace`, so source edits are shared with the host. A few paths
are instead backed by named Docker volumes (declared in `docker-compose.extend.yml`) that
survive container rebuilds:

| Volume | Mounted at | Why |
| --- | --- | --- |
| `node-modules-root`, `node-modules-frontend`, `node-modules-backend` | `node_modules` in the repo root, `frontend/`, `backend/` | The container's own installs. They hide the host's `node_modules`, so installing on one side never replaces the other side's platform-specific native binaries (Rolldown, Tailwind's oxide, Prisma engines). |
| `npm-cache` | `/root/.npm` | npm's download cache, so a rebuild installs from disk. |
| `playwright-cache` | `/root/.cache/ms-playwright` | The Chromium build Storybook's browser tests use. |
| `claude-config` | `/root/.claude` | Claude Code's memory, plans and session history. |

Things to know:

- **Change dependencies inside the container.** `package-lock.json` is still shared. Add or
  bump packages from the container, and if you work from the host, run `npm ci` rather than
  `npm install`, so you don't commit lockfile changes skewed toward your host's platform.
- **Resetting a volume:** find it with `docker volume ls` (names are prefixed with the compose
  project name), remove it with `docker volume rm <name>`, then rebuild the container.
  `docker compose down -v` removes **all** of them, the Postgres data included.
- **A new nested `node_modules`** (e.g. a workspace that gets its own because of a version
  conflict) would land on the shared bind mount. Add a matching volume for it.
- Playwright's system libraries are installed in `Dockerfile`, pinned to a version. Update it
  there when the `playwright` devDependency changes.
