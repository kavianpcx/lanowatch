#!/usr/bin/env bash
# Read-only setup checks; no privileges, network calls, or VPS required.
set -euo pipefail
cd "$(dirname "$0")"
unset PORT LANOWATCH_PUBLIC_PORT
setup=./setup-managed-https.sh
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
cat > "$fixture/ip" <<'STUB'
#!/usr/bin/env bash
printf '1.1.1.1 via 10.1.2.1 dev eth0 src %s uid 0\n    cache\n' "$MOCK_ROUTE_IP"
STUB
chmod +x "$fixture/ip"
export PATH="$fixture:$PATH" MOCK_ROUTE_IP=8.8.4.4
[[ $(bash "$setup" --print-detected-ip) == 8.8.4.4 ]]
plan=$(printf '\n443\n\n' | bash "$setup" --print-plan)
grep -Fx 'Address: https://8.8.4.4/' <<< "$plan"
grep -Fx 'Mode: direct' <<< "$plan"
grep -Fx 'Link hosts: off' <<< "$plan"
plan=$(printf '8.8.4.4\n443\n1\n' | bash "$setup" --print-plan)
grep -Fx 'Mode: direct' <<< "$plan"

export MOCK_ROUTE_IP=10.1.2.3
! bash "$setup" --print-detected-ip >/dev/null 2>&1 || exit 1
plan=$(printf 'watch.lanowatch.org\n443\n2\n' | \
  LANOWATCH_VIDEO_SOURCE_HOSTS=media.lanowatch.org,files.lanowatch.org bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org/' <<< "$plan"
grep -Fx 'Mode: shared' <<< "$plan"
grep -Fx 'Link hosts: media.lanowatch.org,files.lanowatch.org' <<< "$plan"
plan=$(printf 'watch.lanowatch.org\n443\n' | LANOWATCH_ROOM_MODE=shared bash "$setup" --print-plan)
grep -Fx 'Mode: shared' <<< "$plan"
plan=$(printf 'watch.lanowatch.org\n18443\n\n' | bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:18443/' <<< "$plan"
plan=$(printf 'https://Watch.Lanowatch.org/\n18443\n\n' | bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:18443/' <<< "$plan"
plan=$(printf 'watch.lanowatch.org\n\n' | PORT=18443 bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:18443/' <<< "$plan"
custom_env=$(LANOWATCH_PUBLIC_PORT=18443 bash "$setup" --print-caddyfile watch.lanowatch.org)
grep -Fx $'\thttps_port 18443' <<< "$custom_env"
grep -Fx 'https://watch.lanowatch.org:18443 {' <<< "$custom_env"
plan=$(printf 'watch.lanowatch.org\n\n' | LANOWATCH_PUBLIC_PORT=19443 bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:19443/' <<< "$plan"
plan=$(printf 'watch.lanowatch.org:19443\n\n' | PORT=18443 bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:19443/' <<< "$plan"

for invalid in '*.lanowatch.org' 'https://files.lanowatch.org' '127.0.0.1' 'files.lanowatch.org,' 'files.lanowatch.org:8443' 'server.home.arpa'; do
  if printf '8.8.4.4\n443\n' | LANOWATCH_VIDEO_SOURCE_HOSTS="$invalid" bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi
done
if printf '8.8.4.4\n443\n' | LANOWATCH_ROOM_MODE=2 bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi
if printf '8.8.4.4\n443\n3\n' | bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi
if printf 'watch.lanowatch.org\n80\n\n' | bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi

bash "$setup" --print-caddyfile 8.8.4.4 | grep -F 'profile shortlived'
bash "$setup" --print-caddyfile watch.lanowatch.org | grep -Fx 'https://watch.lanowatch.org {'
custom_auto=$(bash "$setup" --print-caddyfile watch.lanowatch.org:8433)
grep -Fx $'\thttps_port 8433' <<< "$custom_auto"
grep -Fx 'https://watch.lanowatch.org:8433 {' <<< "$custom_auto"
! grep -F 'auto_https off' <<< "$custom_auto" || exit 1
! grep -F 'issuer acme' <<< "$custom_auto" || exit 1
if LANOWATCH_TLS_CERT=cert bash "$setup" --print-caddyfile watch.lanowatch.org:8433 >/dev/null 2>&1; then exit 1; fi

(
  export LANOWATCH_TLS_CERT=cert LANOWATCH_TLS_KEY=key LANOWATCH_BACKEND_PORT=18080
  custom=$(bash "$setup" --print-caddyfile https://Watch.Lanowatch.org:8443/)
  grep -Fx 'https://watch.lanowatch.org:8443 {' <<< "$custom"
  grep -F 'auto_https off' <<< "$custom"
  grep -F 'tls "/run/lanowatch-cert/tls.crt" "/run/lanowatch-cert/tls.key"' <<< "$custom"
  grep -F 'reverse_proxy 127.0.0.1:18080' <<< "$custom"
  ! grep -F 'issuer acme' <<< "$custom" || exit 1
  plan=$(printf '8.8.4.4:8443\n' | LANOWATCH_ROOM_MODE=shared bash "$setup" --print-plan)
  grep -Fx 'Address: https://8.8.4.4:8443/' <<< "$plan"
  grep -Fx 'Mode: shared' <<< "$plan"
  for invalid in 0 08443 65536 8443:443 8443/foo '8443?q' 18080; do
    if bash "$setup" --print-caddyfile "watch.lanowatch.org:$invalid" >/dev/null 2>&1; then exit 1; fi
  done
)

plan=$(printf 'watch.lanowatch.org:19443\n\n' | bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:19443/' <<< "$plan"
grep -Fx 'Private backend: 127.0.0.1:8080' <<< "$plan"
plan=$(printf '8.8.4.4:8080\n' | bash "$setup" --print-plan)
grep -Fx 'Address: https://8.8.4.4:8080/' <<< "$plan"
grep -Fx 'Private backend: 127.0.0.1:8081' <<< "$plan"
plan=$(printf 'watch.lanowatch.org\n\n' | PORT=8080 bash "$setup" --print-plan)
grep -Fx 'Address: https://watch.lanowatch.org:8080/' <<< "$plan"
grep -Fx 'Private backend: 127.0.0.1:8081' <<< "$plan"
if printf 'https://https://8.8.4.4\n' | bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi
for invalid in 0 009443 65536 '9443/path' '9443?query'; do
  if printf 'watch.lanowatch.org:%s\n' "$invalid" | bash "$setup" --print-plan >/dev/null 2>&1; then exit 1; fi
done
echo 'Managed setup checks passed.'
