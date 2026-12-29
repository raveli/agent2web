#!/bin/sh
set -eu

: "${A2W_SECRET:?Set A2W_SECRET}"
if [ -z "${A2W_ADMIN_PASSWORD_HASH:-}" ]; then
  : "${A2W_ADMIN_PASSWORD:?Set A2W_ADMIN_PASSWORD_HASH or A2W_ADMIN_PASSWORD}"
fi

# workerd only binds environment secrets named in secrets.required. Pass
# names, never values, and don't require optional secrets that were left blank.
jq -e '
  def supplied: env[.] != null and env[.] != "";
  .secrets.required |= map(
    if . == "A2W_ADMIN_PASSWORD_HASH" and (supplied | not)
    then "A2W_ADMIN_PASSWORD" else . end
  )
  | .secrets.required += (["A2W_API_TOKEN", "A2W_ADMIN_TOTP_SECRET"] | map(select(supplied)))
  | .vars |= with_entries(if (.key | supplied) then .value = env[.key] else . end)
' wrangler.jsonc > wrangler.json

exec workerd serve wrangler.json --experimental "$@"
