# devops-ci-app

Учебное Flask-приложение для практической работы № 10.

CI: Pylint → pytest → Docker build → smoke-test → GHCR.
Публикация образа выполняется только из `main`. В Pull Request выполняются
проверки без push.

- health endpoint: `/health`, returns `{"status":"ok"}`;
- образ: `ghcr.io/swyatoshaq/devops-ci-app`;
- опубликованные платформы: `linux/amd64` и `linux/arm64`;
- основной workflow: `.github/workflows/ci.yml`.
