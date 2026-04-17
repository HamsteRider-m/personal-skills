#!/usr/bin/env bash

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
baseline_script="${script_dir}/collect_vps_network_baseline.sh"

target=""
ssh_port="22"
ssh_identity=""
output_root=""
remote_timeout="2400"
dry_run="0"
run_unlock="1"
run_yabs="1"
run_nexttrace="1"
nexttrace_targets=("223.5.5.5" "119.29.29.29")

usage() {
  cat <<'EOF'
Usage: run_remote_vps_diagnostics.sh <user@host> [options]

Collect remote VPS diagnostics over SSH and generate a local Markdown report.

Options:
  --identity PATH          SSH identity file
  --port PORT              SSH port, default: 22
  --output-dir DIR         Local output root, default: ./runs
  --remote-timeout SEC     Per test timeout in seconds, default: 2400
  --nexttrace-target IP    Add a route test target; may be repeated
  --skip-unlock            Skip check.unlock.media
  --skip-yabs              Skip yabs
  --skip-nexttrace         Skip route tests
  --dry-run                Print planned commands without executing them
  -h, --help               Show this help text

Examples:
  bash scripts/run_remote_vps_diagnostics.sh root@154.17.9.245
  bash scripts/run_remote_vps_diagnostics.sh root@host --identity ~/.ssh/id_ed25519 --port 2222
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --identity)
      ssh_identity="${2:?missing value for --identity}"
      shift 2
      ;;
    --port)
      ssh_port="${2:?missing value for --port}"
      shift 2
      ;;
    --output-dir)
      output_root="${2:?missing value for --output-dir}"
      shift 2
      ;;
    --remote-timeout)
      remote_timeout="${2:?missing value for --remote-timeout}"
      shift 2
      ;;
    --nexttrace-target)
      if [[ ${#nexttrace_targets[@]} -eq 2 && "${nexttrace_targets[0]}" == "223.5.5.5" && "${nexttrace_targets[1]}" == "119.29.29.29" ]]; then
        nexttrace_targets=()
      fi
      nexttrace_targets+=("${2:?missing value for --nexttrace-target}")
      shift 2
      ;;
    --skip-unlock)
      run_unlock="0"
      shift
      ;;
    --skip-yabs)
      run_yabs="0"
      shift
      ;;
    --skip-nexttrace)
      run_nexttrace="0"
      shift
      ;;
    --dry-run)
      dry_run="1"
      shift
      ;;
    --*)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
    *)
      if [[ -n "$target" ]]; then
        echo "Only one target is supported. Extra argument: $1" >&2
        exit 1
      fi
      target="$1"
      shift
      ;;
  esac
done

if [[ -z "$target" ]]; then
  usage >&2
  exit 1
fi

if [[ ! -f "$baseline_script" ]]; then
  echo "Baseline script not found: $baseline_script" >&2
  exit 1
fi

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Required command not found: $1" >&2
    exit 1
  }
}

need_cmd ssh
need_cmd sed
need_cmd awk
need_cmd date
need_cmd mkdir

sanitize_name() {
  printf '%s' "$1" | tr '@:/' '---' | tr -cd 'A-Za-z0-9._-'
}

read_md_field() {
  local file="$1"
  local label="$2"
  [[ -f "$file" ]] || return 0
  awk -v prefix="- **${label}**: " 'index($0, prefix) == 1 { print substr($0, length(prefix) + 1); found=1; exit } END { if (!found) exit 0 }' "$file"
}

read_prefixed_field() {
  local file="$1"
  local label="$2"
  [[ -f "$file" ]] || return 0
  awk -v prefix="${label}: " 'index($0, prefix) == 1 { print substr($0, length(prefix) + 1); found=1; exit } END { if (!found) exit 0 }' "$file"
}

append_report_file_status() {
  local file="$1"
  local label="$2"
  if [[ -f "$file" ]]; then
    printf -- '- %s: `%s`\n' "$label" "$(basename "$file")" >>"$report_file"
  else
    printf -- '- %s: skipped or unavailable\n' "$label" >>"$report_file"
  fi
}

ssh_opts=(-o BatchMode=yes -o ConnectTimeout=10 -p "$ssh_port")
if [[ -n "$ssh_identity" ]]; then
  ssh_opts+=(-i "$ssh_identity")
fi

run_ssh_capture() {
  local outfile="$1"
  shift
  local remote_cmd="$*"

  if [[ "$dry_run" == "1" ]]; then
    {
      echo "# dry-run"
      echo "ssh ${ssh_opts[*]} $target bash -lc $(printf '%q' "$remote_cmd")"
    } >"$outfile"
    return 0
  fi

  ssh "${ssh_opts[@]}" "$target" "bash -lc $(printf '%q' "$remote_cmd")" >"$outfile" 2>&1
}

run_ssh_stdin_capture() {
  local outfile="$1"
  local stdin_file="$2"

  if [[ "$dry_run" == "1" ]]; then
    {
      echo "# dry-run"
      echo "ssh ${ssh_opts[*]} $target 'bash -s --' < $stdin_file"
    } >"$outfile"
    return 0
  fi

  ssh "${ssh_opts[@]}" "$target" 'bash -s --' <"$stdin_file" >"$outfile" 2>&1
}

write_route_summary() {
  local route_file="$1"
  local target_ip="$2"

  if [[ ! -f "$route_file" ]]; then
    printf -- '- `%s`: unavailable\n' "$target_ip" >>"$report_file"
    return
  fi

  if grep -q '^# dry-run$' "$route_file" 2>/dev/null; then
    printf -- '- `%s`: dry-run only\n' "$target_ip" >>"$report_file"
    return
  fi

  local last_hop cn2_note
  last_hop="$(grep -E '([0-9]{1,3}\.){3}[0-9]{1,3}' "$route_file" | tail -n 1 | sed 's/^[[:space:]]*//' || true)"
  cn2_note="no obvious CN2 marker"
  if grep -Eq 'CN2|59\.43\.' "$route_file"; then
    cn2_note="CN2 marker seen"
  fi

  printf -- '- `%s`: %s' "$target_ip" "$cn2_note" >>"$report_file"
  if [[ -n "$last_hop" ]]; then
    printf -- ' | last visible hop: `%s`' "$last_hop" >>"$report_file"
  fi
  printf '\n' >>"$report_file"
}

write_report() {
  local baseline_file="$1"
  local unlock_file="$2"
  local yabs_file="$3"
  shift 3
  local route_files=("$@")

  local generated_at host_name ip_value org_value country_value city_value cpu_value mem_value disk_value
  generated_at="$(read_md_field "$baseline_file" "Generated At")"
  host_name="$(read_md_field "$baseline_file" "Hostname" | head -n 1)"
  ip_value="$(read_md_field "$baseline_file" "IP")"
  org_value="$(read_md_field "$baseline_file" "Org")"
  country_value="$(read_md_field "$baseline_file" "Country")"
  city_value="$(read_md_field "$baseline_file" "City")"
  cpu_value="$(read_md_field "$baseline_file" "CPU" | head -n 1)"
  mem_value="$(read_md_field "$baseline_file" "Memory")"
  disk_value="$(read_md_field "$baseline_file" "Disk /")"

  local xray_status singbox_status netflix_status disney_status youtube_status chatgpt_status gemini_status claude_status spotify_status wikipedia_status
  xray_status="$(awk '/^xray:/ { sub(/^xray:[[:space:]]*/, ""); print; exit }' "$baseline_file" 2>/dev/null || true)"
  singbox_status="$(awk '/^sing-box:/ { sub(/^sing-box:[[:space:]]*/, ""); print; exit }' "$baseline_file" 2>/dev/null || true)"
  netflix_status="$(read_prefixed_field "$unlock_file" 'Netflix')"
  disney_status="$(read_prefixed_field "$unlock_file" 'Disney+')"
  youtube_status="$(read_prefixed_field "$unlock_file" 'YouTube Premium')"
  chatgpt_status="$(read_prefixed_field "$unlock_file" 'ChatGPT')"
  gemini_status="$(read_prefixed_field "$unlock_file" 'Google Gemini')"
  claude_status="$(read_prefixed_field "$unlock_file" 'Claude')"
  spotify_status="$(read_prefixed_field "$unlock_file" 'Spotify Registration')"
  wikipedia_status="$(read_prefixed_field "$unlock_file" 'Wikipedia Editability')"

  local yabs_cpu yabs_ram yabs_disk yabs_distro yabs_kernel
  if [[ -f "$yabs_file" ]]; then
    yabs_cpu="$(awk '/^Processor/ { sub(/^Processor[[:space:]]*:[[:space:]]*/, ""); print; exit }' "$yabs_file" 2>/dev/null || true)"
    yabs_ram="$(awk '/^RAM/ { sub(/^RAM[[:space:]]*:[[:space:]]*/, ""); print; exit }' "$yabs_file" 2>/dev/null || true)"
    yabs_disk="$(awk '/^Disk/ { sub(/^Disk[[:space:]]*:[[:space:]]*/, ""); print; exit }' "$yabs_file" 2>/dev/null || true)"
    yabs_distro="$(awk '/^Distro/ { sub(/^Distro[[:space:]]*:[[:space:]]*/, ""); print; exit }' "$yabs_file" 2>/dev/null || true)"
    yabs_kernel="$(awk '/^Kernel/ { sub(/^Kernel[[:space:]]*:[[:space:]]*/, ""); print; exit }' "$yabs_file" 2>/dev/null || true)"
  else
    yabs_cpu=""
    yabs_ram=""
    yabs_disk=""
    yabs_distro=""
    yabs_kernel=""
  fi

  {
    echo "# VPS Network Diagnostics Report"
    echo
    echo "- **Target**: \`$target\`"
    [[ -n "$generated_at" ]] && echo "- **Generated At**: $generated_at"
    [[ -n "$host_name" ]] && echo "- **Hostname**: $host_name"
    echo
    echo "## Executive Summary"
    echo
    if [[ -n "$chatgpt_status" || -n "$netflix_status" || -n "$yabs_cpu" ]]; then
      echo "This run collected baseline host facts together with unlock, throughput, and route signals. Treat the findings below as measured evidence; any root-cause phrasing should be read as a best-effort inference from those results."
    else
      echo "This run completed a partial diagnostic collection. Some heavy tests were skipped or unavailable, so the report should be treated as an incomplete first-pass baseline."
    fi
    echo
    echo "## Verified Facts"
    echo
    [[ -n "$ip_value" ]] && echo "- Public IP: \`$ip_value\`"
    [[ -n "$org_value" ]] && echo "- Provider / Org: $org_value"
    if [[ -n "$city_value" || -n "$country_value" ]]; then
      echo "- Geo: ${city_value:-unknown}${city_value:+, }${country_value:-unknown}"
    fi
    [[ -n "$cpu_value" ]] && echo "- Baseline CPU: $cpu_value"
    [[ -n "$mem_value" ]] && echo "- Baseline Memory: $mem_value"
    [[ -n "$disk_value" ]] && echo "- Baseline Disk: $disk_value"
    [[ -n "$xray_status" ]] && echo "- xray status: \`$xray_status\`"
    [[ -n "$singbox_status" ]] && echo "- sing-box status: \`$singbox_status\`"
    [[ -n "$yabs_cpu" ]] && echo "- YABS CPU: $yabs_cpu"
    [[ -n "$yabs_ram" ]] && echo "- YABS RAM: $yabs_ram"
    [[ -n "$yabs_disk" ]] && echo "- YABS Disk: $yabs_disk"
    [[ -n "$yabs_distro" ]] && echo "- YABS Distro: $yabs_distro"
    [[ -n "$yabs_kernel" ]] && echo "- YABS Kernel: $yabs_kernel"
    echo
    echo "## Unlock Snapshot"
    echo
    [[ -n "$netflix_status" ]] && echo "- Netflix: $netflix_status"
    [[ -n "$disney_status" ]] && echo "- Disney+: $disney_status"
    [[ -n "$youtube_status" ]] && echo "- YouTube Premium: $youtube_status"
    [[ -n "$chatgpt_status" ]] && echo "- ChatGPT: $chatgpt_status"
    [[ -n "$gemini_status" ]] && echo "- Google Gemini: $gemini_status"
    [[ -n "$claude_status" ]] && echo "- Claude: $claude_status"
    [[ -n "$spotify_status" ]] && echo "- Spotify Registration: $spotify_status"
    [[ -n "$wikipedia_status" ]] && echo "- Wikipedia Editability: $wikipedia_status"
    if [[ -z "$netflix_status$disney_status$youtube_status$chatgpt_status$gemini_status$claude_status$spotify_status$wikipedia_status" ]]; then
      echo "- Unlock script skipped or did not produce parseable summary lines."
    fi
    echo
    echo "## Route Snapshot"
    echo
  } >"$report_file"

  local index=0
  for target_ip in "${nexttrace_targets[@]}"; do
    write_route_summary "${route_files[$index]:-}" "$target_ip"
    index=$((index + 1))
  done

  {
    echo
    echo "## YABS fio Excerpts"
    echo
    if [[ -f "$yabs_file" ]]; then
      echo '```text'
      grep -E 'blocksize|Processor|CPU cores|RAM|Swap|Disk|Distro|Kernel' "$yabs_file" || true
      echo '```'
    else
      echo "yabs skipped or unavailable."
    fi
    echo
    echo "## Artifacts"
    echo
  } >>"$report_file"

  append_report_file_status "$baseline_file" "baseline"
  append_report_file_status "$unlock_file" "unlock"
  append_report_file_status "$yabs_file" "yabs"

  local index=0
  for target_ip in "${nexttrace_targets[@]}"; do
    append_report_file_status "${route_files[$index]:-}" "route $target_ip"
    index=$((index + 1))
  done
}

timestamp="$(date '+%Y%m%d-%H%M%S')"
default_root="${PWD}/runs"
output_root="${output_root:-$default_root}"
run_dir="${output_root%/}/${timestamp}-$(sanitize_name "$target")"
mkdir -p "$run_dir"

baseline_file="${run_dir}/baseline.md"
unlock_file="${run_dir}/unlock-media.txt"
yabs_file="${run_dir}/yabs.txt"
report_file="${run_dir}/report.md"
route_files=()

echo "Output directory: $run_dir"

echo "[1/4] Collecting baseline..."
if ! run_ssh_stdin_capture "$baseline_file" "$baseline_script"; then
  echo "Baseline collection failed. See: $baseline_file" >&2
fi

if [[ "$run_unlock" == "1" ]]; then
  echo "[2/4] Running check.unlock.media..."
  unlock_cmd="timeout ${remote_timeout} bash <(curl -L -s check.unlock.media)"
  if ! run_ssh_capture "$unlock_file" "$unlock_cmd"; then
    echo "Unlock test failed or timed out. See: $unlock_file" >&2
  fi
fi

if [[ "$run_yabs" == "1" ]]; then
  echo "[3/4] Running yabs..."
  yabs_cmd="timeout ${remote_timeout} bash -lc 'curl -sL yabs.sh | bash -s -- -g'"
  if ! run_ssh_capture "$yabs_file" "$yabs_cmd"; then
    echo "YABS failed or timed out. See: $yabs_file" >&2
  fi
fi

if [[ "$run_nexttrace" == "1" ]]; then
  echo "[4/4] Running route tests..."
  for target_ip in "${nexttrace_targets[@]}"; do
    route_file="${run_dir}/route-${target_ip//./-}.txt"
    route_files+=("$route_file")
    route_cmd="timeout ${remote_timeout} bash -lc 'if command -v nexttrace >/dev/null 2>&1; then nexttrace -n -m 16 ${target_ip}; elif command -v tracepath >/dev/null 2>&1; then tracepath ${target_ip}; elif command -v traceroute >/dev/null 2>&1; then traceroute ${target_ip}; else echo no nexttrace tracepath or traceroute found; fi'"
    if ! run_ssh_capture "$route_file" "$route_cmd"; then
      echo "Route test failed for ${target_ip}. See: $route_file" >&2
    fi
  done
fi

write_report "$baseline_file" "$unlock_file" "$yabs_file" "${route_files[@]}"

echo "Report written to: $report_file"
