# Development image: the backend serving the frontend produced and constantly updated by Vite. 
# In this mode, the backend is not built, but is instead run in development mode by tsx and the frontend is served by Vite's dev server.
# Used by the `dev` service in docker-compose.yml.

FROM node:22-bookworm-slim
WORKDIR /app

# Manifests first, so dependency installs are cached until one changes.
COPY package.json package-lock.json ./
COPY packages/ packages/
COPY frontend/package.json frontend/
COPY backend/package.json backend/
RUN npm ci

COPY ./ ./
RUN npm run db:generate -w backend \
 && npm run build -w backend \
 && npm run build -w frontend

# Prisma's migration engine links against OpenSSL.
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssl \
 && rm -rf /var/lib/apt/lists/*


ENV NODE_ENV=development
EXPOSE 3000


# CMD ["sh", "-c", "npm run -w backend db:migrate && npm run -w backend db:seed && concurrently -n frontend,backend -c blue,green \"npm run dev -w frontend\" \"tsx backend/src/main.ts\""]
