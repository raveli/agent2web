# Run agent2web with Docker Compose

This runs one workerd instance. D1, R2 and the daily cleanup trigger use
workerd's experimental local bindings. No Cloudflare account is needed.

1. From the repository root, run `npm ci` and `npm run gen-secrets` with Node 22+.
   Save the admin password separately.
2. Copy `.dev.vars.example` to `self-hosted/.env`. Fill in `A2W_SECRET` and
   `A2W_ADMIN_PASSWORD_HASH` from the output. Keep the signing secret stable.
   `A2W_ADMIN_PASSWORD` also works instead of the hash, but stores the password
   in plaintext. Leave `A2W_API_TOKEN` and `A2W_ADMIN_TOTP_SECRET` empty unless
   you want bearer access to `/mcp` or an authenticator code at sign-in.
3. Start the service and open <http://127.0.0.1:8787/admin>:

   ```sh
   cd self-hosted
   docker compose -f compose.example.yaml up -d
   ```

If the GitHub package is private, sign in to `ghcr.io` with package read access.
To build locally instead, run `docker build -f self-hosted/Dockerfile -t ghcr.io/perqin/agent2web:latest .`
from the repository root, then add `--pull never` to the Compose command.

For a public endpoint, set `A2W_PUBLIC_URL` in `.env` to the exact HTTPS
origin before signing in, and proxy requests to port 8787 preserving `Host`.
Strip client-supplied `CF-Connecting-IP` and `X-Forwarded-For` headers, then
set `X-Forwarded-For` to the real client IP from the connection or a trusted
upstream proxy. Otherwise, clients can spoof their IP to bypass per-IP rate limits.

You can also set `A2W_SITES_BASE_DOMAIN` for wildcard hosting and
`A2W_MAX_SITE_BYTES` to override the 25 MiB limit. Run `up -d` again after edits.

The entrypoint renders `wrangler.json` from the JSON subset of `wrangler.jsonc`.
Only configured secret names go into the file. Back up `.env` securely and the
`agent2web-data` volume mounted at `/data` (database and site files). Do not
use `down -v` unless you intend to delete the data.
