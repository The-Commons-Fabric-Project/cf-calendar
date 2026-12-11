# Development image for the `dev` service (.devcontainer/docker-compose.extend.yml).
# The repo is bind-mounted over /workspace, so nothing is copied or built here:
# dependency install, Prisma generate/migrate and seeding run in devcontainer.json's
# postCreateCommand, once the container's environment (DATABASE_URL) and the db service exist.

FROM node:26-trixie-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      git openssl ca-certificates less procps \
 && rm -rf /var/lib/apt/lists/*

# Chromium's system libraries for Storybook's browser tests, installed here so the image
# layer caches them; postCreateCommand only downloads the browser itself. Keep the version
# in step with frontend's `playwright` devDependency.
ARG PLAYWRIGHT_VERSION=1.62.1
RUN npx -y playwright@${PLAYWRIGHT_VERSION} install-deps chromium \
 && rm -rf /root/.npm /var/lib/apt/lists/*

WORKDIR /workspace
