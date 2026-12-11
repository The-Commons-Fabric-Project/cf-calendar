# Production image: the backend serving the built frontend. Used by the `app` # service in docker-compose.yml.
# This image uses a "multi-stage build", which first builds the backend and frontend in a separate image, then copies the built artifacts into this image. This keeps the final image small and free of build dependencies.
# However, that means it cannot be used for development, because the original code is stripped out.


FROM node:22-bookworm-slim AS build
WORKDIR /app

# Manifests first, so dependency installs are cached until one changes.
COPY package.json package-lock.json ./
COPY packages/ packages/
COPY frontend/package.json frontend/
COPY backend/package.json backend/
RUN npm ci

COPY frontend/ frontend/
COPY backend/ backend/
RUN npm run db:generate -w backend \
 && npm run build -w backend \
 && npm run build -w frontend

FROM node:22-bookworm-slim
# Prisma's migration engine links against OpenSSL.
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl ca-certificates \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app

# Copied whole rather than file by file: workspaces can hold their own
# node_modules when versions conflict, and devDependencies are kept because
# `prisma migrate deploy` needs the prisma CLI and the dotenv that
# prisma.config.ts imports.
COPY --from=build /app ./

WORKDIR /app/backend
ENV NODE_ENV=production
EXPOSE 3000

# Not `npm start`: its --env-file=.env fails when no .env exists, and compose
# supplies the environment directly.
CMD ["sh", "-c", "npx prisma migrate deploy && exec node dist/main.js"]
