# VPS Network Diagnostics Workflow

## Scope

Use this file when the main `SKILL.md` has already triggered and you need the detailed command matrix or a tighter workflow for a real host.

## Minimal Triage Flow

1. Confirm the symptom.
2. Decide whether the fault looks server-side, path-side, protocol-side, or IP-quality-side.
3. Run the bundled baseline collector.
4. Select one focused deep test per hypothesis.
5. Write a report with findings, likely cause, and next action.

## Command Matrix

### Baseline

Use when you have shell access and need a quick snapshot:

```bash
bash scripts/collect_vps_network_baseline.sh
```

What it gives:

- system and kernel facts
- IP / ASN / geo consistency
- routes and DNS
- listening sockets
- common proxy service status
- quick ICMP and HTTP probes

### Remote End-To-End Run

Use when you can SSH to the VPS and want one local folder containing raw outputs plus a generated report:

```bash
bash scripts/run_remote_vps_diagnostics.sh root@host
```

Useful flags:

```bash
bash scripts/run_remote_vps_diagnostics.sh root@host \
  --identity ~/.ssh/id_ed25519 \
  --port 22 \
  --output-dir ./runs \
  --nexttrace-target 223.5.5.5 \
  --nexttrace-target 119.29.29.29
```

Behavior:

- collects a baseline first
- runs `check.unlock.media`
- runs `yabs` with `-g` to skip Geekbench
- prefers `nexttrace`; falls back to `tracepath` or `traceroute`
- writes raw logs and a Markdown report locally

### Service Health

Use when the user suspects the node itself is broken.

```bash
systemctl --no-pager --full status xray sing-box nginx caddy
journalctl -u xray -n 100 --no-pager
ss -lntup
curl -I -m 10 https://cp.cloudflare.com/generate_204
```

Interpretation:

- services down or crash-looping -> server-side problem
- no listeners on expected ports -> config or startup problem
- local HTTP probes fail -> outbound or DNS problem

### Route Quality

Use when latency, jitter, or ISP-specific slowness is the symptom.

```bash
nexttrace -n 223.5.5.5
nexttrace -n 119.29.29.29
mtr -rwzc 20 1.1.1.1
mtr -rwzc 20 223.5.5.5
```

Interpretation:

- direct, stable backbone path -> route is likely fine for that destination
- sudden latency spikes or loss on a shared upstream -> path-side problem
- different Chinese destinations taking very different paths -> route quality is destination-specific, not universally good or bad

### IP Quality And Region

Use when the user suspects the IP is dirty, mislocated, blocked, or not native enough.

```bash
curl -4 -fsSL ipinfo.io/json
curl -4 -fsSL 'http://ip-api.com/json/?fields=status,country,regionName,city,isp,as,query'
```

Optional heavy checks:

```bash
bash <(curl -Ls IP.Check.Place)
bash <(curl -L -s check.unlock.media)
```

Interpretation:

- ASN, city, country consistent with the provider -> identity looks normal
- unlock good for target region -> suitable as landing node
- CAPTCHA, registration failure, or partial AI access -> IP quality is mixed, not necessarily unusable

### Throughput And Provider Baseline

Use when the user wants a benchmark or suspects the server egress is weak.

```bash
curl -sL yabs.sh | bash -s -- -g
speedtest
curl -4 -L -o /dev/null -w 'connect=%{time_connect} starttransfer=%{time_starttransfer} total=%{time_total}\n' https://speed.cloudflare.com/__down?bytes=20000000
```

Interpretation:

- good server self-download but poor user experience -> path/protocol issue is more likely than bad node capacity
- consistently weak throughput across multiple probes -> provider-side or host-side constraint

### Protocol-Specific Checks

Use when "closing UDP helps", media sites buffer strangely, or one transport is unstable.

```bash
tracepath 1.1.1.1
ping -c 4 1.1.1.1
grep -RniE 'udp|xudp|quic' /etc/xray /usr/local/etc/xray /etc/sing-box 2>/dev/null
tcpdump -ni any udp and host 1.1.1.1
```

Interpretation:

- TCP healthy + UDP unhealthy -> UDP path or protocol issue
- large MTU path problems -> fragmentation or black-hole risk
- config explicitly enabling UDP/XUDP on a weak path -> consider disabling for stability first

## Reporting Template

Use this shape for the final output:

```markdown
# VPS Network Test Report

## Executive Summary
- one paragraph

## Verified Facts
- measured result 1
- measured result 2

## Likely Root Cause
- clearly labeled inference

## Strengths
- item 1
- item 2

## Risks / Limitations
- item 1
- item 2

## Recommended Next Step
- smallest change with highest expected signal
```

## Escalation Rules

Escalate carefully when:

- the user wants to change protocol defaults with non-obvious tradeoffs
- packet capture or firewall edits could affect live traffic
- results conflict across destinations and you need more than one hypothesis alive at once

If you cannot prove a cause, say what you ruled out and what remains most likely.
