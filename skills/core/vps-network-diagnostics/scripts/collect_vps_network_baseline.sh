#!/usr/bin/env bash

set -euo pipefail

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: collect_vps_network_baseline.sh

Collect a compact Linux VPS network baseline in Markdown:
  - system, kernel, virtualization
  - public IP / geo / ASN
  - routes, interfaces, resolvers
  - listening ports
  - common proxy service status
  - quick ICMP and HTTP timing probes

Run locally on the VPS or pipe over SSH:
  bash collect_vps_network_baseline.sh
  ssh root@host 'bash -s' < collect_vps_network_baseline.sh
EOF
  exit 0
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is intended for Linux VPS hosts." >&2
  exit 1
fi

have_cmd() {
  command -v "$1" >/dev/null 2>&1
}

section() {
  printf '\n## %s\n\n' "$1"
}

print_code_block() {
  local lang="${1:-text}"
  shift || true
  printf '```%s\n' "$lang"
  "$@"
  printf '```\n'
}

kv_line() {
  printf -- '- **%s**: %s\n' "$1" "${2:-unknown}"
}

read_json_field() {
  local json_input="${1:-}"
  local field_path="${2:-}"
  JSON_INPUT="$json_input" python3 - "$field_path" <<'PY'
import json
import os
import sys

path = sys.argv[1].split(".")
raw = os.environ.get("JSON_INPUT", "")
try:
    data = json.loads(raw)
    value = data
    for part in path:
        if part:
            value = value[part]
    if isinstance(value, (dict, list)):
        print(json.dumps(value, ensure_ascii=False))
    else:
        print(value)
except Exception:
    pass
PY
}

trim() {
  awk '{$1=$1;print}'
}

hostname_value="$(hostname 2>/dev/null || true)"
timestamp_value="$(date '+%Y-%m-%d %H:%M:%S %Z' 2>/dev/null || true)"
os_pretty="unknown"
if [[ -r /etc/os-release ]]; then
  os_pretty="$(. /etc/os-release && echo "${PRETTY_NAME:-unknown}")"
fi

kernel_value="$(uname -r 2>/dev/null || true)"
uptime_value="$(uptime -p 2>/dev/null | trim || true)"
virt_value="unknown"
if have_cmd systemd-detect-virt; then
  virt_value="$(systemd-detect-virt 2>/dev/null || echo none)"
fi

cpu_model="unknown"
if have_cmd lscpu; then
  cpu_model="$(lscpu | awk -F: '/Model name/ {print $2; exit}' | trim)"
elif [[ -r /proc/cpuinfo ]]; then
  cpu_model="$(awk -F: '/model name/ {print $2; exit}' /proc/cpuinfo | trim)"
fi
cpu_cores="$(nproc 2>/dev/null || true)"
mem_value="$(free -h 2>/dev/null | awk '/^Mem:/ {print $2 " total / " $3 " used"}' || true)"
swap_value="$(free -h 2>/dev/null | awk '/^Swap:/ {print $2 " total / " $3 " used"}' || true)"
disk_value="$(df -h / 2>/dev/null | awk 'NR==2 {print $2 " total / " $3 " used / " $4 " avail"}' || true)"

ipinfo_json=""
ipapi_json=""
if have_cmd curl; then
  ipinfo_json="$(curl -4 -m 8 -fsSL https://ipinfo.io/json 2>/dev/null || true)"
  ipapi_json="$(curl -4 -m 8 -fsSL 'http://ip-api.com/json/?fields=status,country,regionName,city,isp,as,query' 2>/dev/null || true)"
fi

printf '# VPS Network Baseline\n\n'
kv_line "Generated At" "${timestamp_value:-unknown}"
kv_line "Hostname" "${hostname_value:-unknown}"

section "System"
kv_line "OS" "$os_pretty"
kv_line "Kernel" "${kernel_value:-unknown}"
kv_line "Uptime" "${uptime_value:-unknown}"
kv_line "Virtualization" "${virt_value:-unknown}"
kv_line "CPU" "${cpu_model:-unknown}"
kv_line "vCPU" "${cpu_cores:-unknown}"
kv_line "Memory" "${mem_value:-unknown}"
kv_line "Swap" "${swap_value:-unknown}"
kv_line "Disk /" "${disk_value:-unknown}"

section "Public Identity"
if [[ -n "$ipinfo_json" ]]; then
  kv_line "IP" "$(read_json_field "$ipinfo_json" "ip")"
  kv_line "Hostname" "$(read_json_field "$ipinfo_json" "hostname")"
  kv_line "City" "$(read_json_field "$ipinfo_json" "city")"
  kv_line "Region" "$(read_json_field "$ipinfo_json" "region")"
  kv_line "Country" "$(read_json_field "$ipinfo_json" "country")"
  kv_line "Org" "$(read_json_field "$ipinfo_json" "org")"
fi
if [[ -n "$ipapi_json" ]]; then
  kv_line "IP-API City" "$(read_json_field "$ipapi_json" "city")"
  kv_line "IP-API Region" "$(read_json_field "$ipapi_json" "regionName")"
  kv_line "IP-API Country" "$(read_json_field "$ipapi_json" "country")"
  kv_line "ISP" "$(read_json_field "$ipapi_json" "isp")"
  kv_line "AS" "$(read_json_field "$ipapi_json" "as")"
fi
if [[ -z "$ipinfo_json" && -z "$ipapi_json" ]]; then
  echo "Public IP lookup skipped or failed."
fi

section "Interfaces And Routing"
if have_cmd ip; then
  echo '```text'
  ip -br addr 2>/dev/null || true
  echo
  ip route show default 2>/dev/null || true
  if ip -6 route show default >/dev/null 2>&1; then
    echo
    ip -6 route show default 2>/dev/null || true
  fi
  echo '```'
else
  echo "ip command not available."
fi

section "Resolvers"
if [[ -r /etc/resolv.conf ]]; then
  print_code_block text sed -n '1,80p' /etc/resolv.conf
else
  echo "/etc/resolv.conf not readable."
fi

section "Listening Ports"
if have_cmd ss; then
  print_code_block text ss -lntup
else
  echo "ss command not available."
fi

section "Service Status"
if have_cmd systemctl; then
  echo '```text'
  for service in xray sing-box nginx caddy hysteria-server hysteria docker; do
    if systemctl list-unit-files "${service}.service" >/dev/null 2>&1; then
      printf '%s: ' "$service"
      systemctl is-active "$service" 2>/dev/null || true
    fi
  done
  echo '```'
else
  echo "systemctl not available."
fi

section "Reachability"
if have_cmd ping; then
  echo '```text'
  for target in 1.1.1.1 8.8.8.8 223.5.5.5; do
    printf '==> %s\n' "$target"
    ping -c 2 -W 2 "$target" 2>/dev/null | tail -n 2 || true
    echo
  done
  echo '```'
else
  echo "ping command not available."
fi

section "HTTP Timing Probes"
if have_cmd curl; then
  echo '```text'
  for url in https://cp.cloudflare.com/generate_204 https://www.cloudflare.com/cdn-cgi/trace https://www.google.com/generate_204; do
    printf '==> %s\n' "$url"
    curl -4 -L -o /dev/null -m 15 -sS -w 'remote_ip=%{remote_ip} connect=%{time_connect}s tls=%{time_appconnect}s starttransfer=%{time_starttransfer}s total=%{time_total}s http=%{http_code}\n' "$url" || true
    echo
  done
  echo '```'
else
  echo "curl not available."
fi

section "Firewall Snapshot"
if have_cmd nft; then
  print_code_block text sh -c 'nft list ruleset 2>/dev/null | sed -n "1,120p"'
elif have_cmd iptables; then
  print_code_block text sh -c 'iptables -S 2>/dev/null | sed -n "1,120p"'
else
  echo "No nftables or iptables command found."
fi
