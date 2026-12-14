# Togiva Core API — container packaging.
#
# One build, two runtime targets:
#   docker build --target api    -t togiva-api .
#   docker build --target worker -t togiva-worker .
# Both processes take the same environment:
# DATABASE_URL, CONNECTION_CODE_HMAC_KEYS (+ CONNECTION_CODE_ACTIVE_KEY_VERSION),
# AUTH_JWKS_URL + AUTH_ISSUER (preferred) or AUTH_JWT_SECRET, CORS_ALLOWED_ORIGINS.

FROM node:22-slim AS base
ENV PNPM_HOME=/pnpm
ENV PATH=$PNPM_HOME:$PATH
RUN corepack enable && corepack prepare pnpm@10.28.0 --activate
WORKDIR /app
COPY . .
RUN pnpm install --frozen-lockfile
RUN pnpm build

FROM base AS api
EXPOSE 4000
CMD ["pnpm", "--filter", "@togiva/api", "start"]

FROM base AS worker
CMD ["pnpm", "--filter", "@togiva/api", "worker"]
