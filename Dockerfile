# syntax=docker/dockerfile:1

FROM node:22-slim AS builder

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

COPY package.json package-lock.json tsconfig.json tsconfig.build.json ./
RUN npm ci

COPY src ./src
RUN npm run build && npm prune --omit=dev

FROM node:22-slim

WORKDIR /app

COPY --chown=node:node package.json policy.yaml glama.json ./
COPY --chown=node:node bin ./bin
COPY --chown=node:node --from=builder /app/dist ./dist
COPY --chown=node:node --from=builder /app/node_modules ./node_modules

RUN mkdir -p /app/.agent-undo && chown -R node:node /app

USER node

ENTRYPOINT ["node", "/app/bin/agent-undo"]
CMD ["mcp"]
