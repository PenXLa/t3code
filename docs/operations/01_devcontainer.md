# Dev container

Run `vp run dev` inside the [container](../../.devcontainer/devcontainer.json).
Use the printed pairing URL through the forwarded web port. If Codespaces rejects it,
set `T3CODE_DEV_ALLOWED_ORIGINS` to the forwarded origin and restart.

`T3CODE_HOME` points at the workspace's gitignored `.t3`. User caches, Codex state, local tools, and SSH configuration persist in the gitignored `.devcontainer/data` directory through home-directory symlinks. `node_modules` stays in the workspace; no named Docker volumes are used. Run tooling inside the container.

Use the host for windowed Electron and native mobile builds. The image omits Tailscale.
