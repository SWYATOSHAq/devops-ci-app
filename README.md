# devops-ci-app

Учебное Flask-приложение для практической работы № 10.

CI: Pylint → pytest → Docker build → smoke-test → GHCR → deploy to `devops-vm`.
Публикация и развёртывание выполняются только после push в `main`. В Pull
Request выполняются проверки и smoke-test без публикации и деплоя.

## Deployment runner

The VM uses a private Host-only address, so the `deploy` job needs a self-hosted
macOS ARM64 GitHub Actions runner on the Mac that can reach it. Register the
runner with labels `self-hosted`, `macOS`, and `ARM64`. Run it as the same macOS
user that has Docker Desktop and the `devops` SSH alias configured in
`~/.ssh/config`, with the VM host key trusted in `~/.ssh/known_hosts`.

After the `image` job publishes the commit-SHA image to GHCR, `deploy` transfers
the ARM64 image to the VM over SSH, replaces the `devops-ci-app` container,
checks `/health`, and restores the previous image if the health check fails.
The container remains bound to `127.0.0.1:5000`; the existing Nginx reverse
proxy continues serving it. Pull requests never run on the self-hosted runner.

- health endpoint: `/health`, returns `{"status":"ok"}`;
- образ: `ghcr.io/swyatoshaq/devops-ci-app`;
- опубликованные платформы: `linux/amd64` и `linux/arm64`;
- основной workflow: `.github/workflows/ci.yml`.
