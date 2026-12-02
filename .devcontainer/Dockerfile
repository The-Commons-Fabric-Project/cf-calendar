# Development image: the backend serving the frontend produced and constantly updated by Vite. 
# In this mode, the backend is not built, but is instead run in development mode by tsx and the frontend is served by Vite's dev server.
# Used by the `dev` service in docker-compose.yml.

FROM node:22-bookworm-slim
WORKDIR /workspace

# Manifests first, so dependency installs are cached until one changes.
COPY package.json package-lock.json ./
COPY packages/ packages/
COPY frontend/package.json frontend/
COPY backend/package.json backend/
RUN npm install

COPY ./ ./
RUN npm run db:generate -w backend \
    && npm run db:migrate -w backend \
    && npx tsx backend/prisma/seed/seed.ts




# CMD ["sh", "-c", "concurrently -n frontend,backend -c blue,green \"npm run dev -w frontend\" \"npx tsx backend/src/main.ts\""]
