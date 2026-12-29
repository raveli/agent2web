FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json ./
COPY scripts/bundle-worker.mjs ./scripts/
COPY src/ ./src/
COPY test/ ./test/
RUN npm run build

FROM docker.io/cloudflare/workerd:latest
LABEL org.opencontainers.image.source="https://github.com/perqin/agent2web" \
      org.opencontainers.image.title="agent2web" \
      org.opencontainers.image.licenses="MIT"
# The distroless runtime has no shell. Both of these binaries are static.
COPY --from=docker.io/library/busybox:musl /bin/busybox /bin/sh
COPY --from=ghcr.io/jqlang/jq:1.8.2 /jq /usr/local/bin/jq
WORKDIR /home/nonroot
COPY --from=build /app/build/worker.bundle.js ./build/
COPY self-hosted/wrangler.jsonc self-hosted/entrypoint.sh ./
ENTRYPOINT ["/bin/sh", "entrypoint.sh"]
CMD ["--socket-addr=http=*:8787", "--data-dir=/data"]
