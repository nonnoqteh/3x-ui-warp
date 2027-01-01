#!/usr/bin/env bash
set -euo pipefail
check_warp() {
  ss -H -lnt 'sport = :40000' | grep -F '127.0.0.1:40000' || return 1
  curl -q -fsS --max-time 10 --noproxy '' --proxy socks5h://127.0.0.1:40000 https://www.cloudflare.com/cdn-cgi/trace | grep -Ex 'warp=(on|plus)'
}
case ${1:-check} in
  check) warp-cli status; check_warp; exit ;;
  install) ;;
  *) echo "Usage: bash warp.sh [install|check]" >&2; exit 2 ;;
esac
[[ $EUID == 0 ]] || { echo "Run install as root"; exit 1; }
source /etc/os-release
[[ $ID == ubuntu && $VERSION_CODENAME =~ ^(jammy|noble)$ ]] || { echo "Requires Ubuntu 22.04 or 24.04"; exit 1; }
apt-get update
apt-get install -y ca-certificates curl gnupg iproute2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsS https://pkg.cloudflareclient.com/pubkey.gpg | gpg --dearmor -o "$tmp/key.gpg"
key=/usr/share/keyrings/cloudflare-warp-archive-keyring.gpg
install -m 0644 "$tmp/key.gpg" "$key"
echo "deb [signed-by=$key] https://pkg.cloudflareclient.com/ $VERSION_CODENAME main" > /etc/apt/sources.list.d/cloudflare-client.list
apt-get update
apt-get install -y cloudflare-warp
systemctl enable --now warp-svc
sleep 3
warp-cli registration show >/dev/null || warp-cli registration new
warp-cli mode proxy
warp-cli connect
for i in {1..8}; do
  sleep 2
  if check_warp; then echo "WARP OK"; exit 0; fi
done
echo "Check warp-cli status and the local proxy port" >&2
exit 1
