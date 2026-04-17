---
name: vps-network-diagnostics
description: Diagnose VPS network quality and proxy-node faults. Use when a user wants to benchmark a VPS, verify线路/解锁/IP quality, investigate slow websites, packet loss, high latency, UDP or XUDP instability, suspected bans or abuse reports, routing anomalies, or determine whether a problem lives on the client side, server side, or path between them.
---

# VPS Network Diagnostics

Run a structured workflow for VPS network testing and fault isolation. Bias toward evidence collection first, then route quality, then protocol-specific hypotheses, and finish with a concise report that separates facts from inference.

## Quick Start

Use this skill when the user asks for any of the following:

- Test a VPS for overall network quality
- Check whether a proxy node is slow, unstable, or partially blocked
- Compare whether the fault is in the VPS itself or on the client-to-node path
- Investigate UDP, XUDP, QUIC, MTU, DNS, or routing issues
- Validate streaming unlock, AI availability, region/IP consistency, or suspected reputation problems

If you have shell access to the VPS, collect a baseline first:

```bash
bash scripts/collect_vps_network_baseline.sh
```

Over SSH:

```bash
ssh root@host 'bash -s' < scripts/collect_vps_network_baseline.sh
```

For an end-to-end remote run that collects baseline, unlock, yabs, and route tests and then writes a Markdown report locally:

```bash
bash scripts/run_remote_vps_diagnostics.sh root@host
```

Then choose deeper tests from [references/workflow.md](references/workflow.md) based on the symptom.

## Workflow

### 1. Define the fault domain

Classify the user's symptom before touching tools:

- **Server self-problem**: service down, ports closed, CPU/RAM/disk exhausted, outbound broken
- **Path problem**: packet loss, routing detour, intermittent slowness, ISP-specific degradation
- **Protocol problem**: TCP works but UDP/XUDP/QUIC is unstable, MTU mismatch, DNS pathologies
- **IP quality problem**: unlock failure, region mismatch, CAPTCHA, abuse suspicion, outbound filtering

If the user already hints that "关掉 UDP 就变快了", treat that as a strong signal that the bottleneck is on the client-to-node path or protocol layer, not a generic server failure.

### 2. Collect a baseline

Always gather these facts first:

- OS, kernel, virtualization, CPU, RAM, disk
- Public IP identity and ASN consistency
- Default route, interface addresses, DNS resolvers
- Listening ports and relevant service status
- Quick reachability and HTTP timing probes

Use the bundled script for the first pass:

- [scripts/collect_vps_network_baseline.sh](scripts/collect_vps_network_baseline.sh)
- [scripts/run_remote_vps_diagnostics.sh](scripts/run_remote_vps_diagnostics.sh)

If the baseline already shows service failure, firewall blockage, or no outbound connectivity, fix that before running long benchmark scripts.

### 3. Choose the right deep tests

Use the lightest test that can prove or falsify the current hypothesis:

- **Route quality**: `nexttrace`, `mtr`, `traceroute`
- **Node self-health**: `ss -lntup`, `systemctl status`, `journalctl`, quick `curl -w`
- **IP quality / region**: `ipinfo.io`, `ip-api.com`, `IP.Check.Place`
- **Unlock / AI availability**: `check.unlock.media`, `RegionRestrictionCheck`
- **Throughput / disk / provider baseline**: `yabs`, `speedtest`, direct `curl` probes
- **Packet-level issues**: `tcpdump`, `tracepath`, MTU verification

Detailed command selection lives in [references/workflow.md](references/workflow.md).

### 4. Map results to likely causes

Use these high-confidence patterns:

- VPS outbound and service health are good, but user browsing is still slow:
  client-to-node path issue is more likely than server-side failure.
- TCP-based sites work, but UDP-dependent modes degrade or stall:
  suspect UDP/XUDP/QUIC path instability, MTU mismatch, or ISP shaping.
- IP location, ASN, and unlock results look healthy, but specific sites throttle:
  suspect destination-specific policy, browser fingerprinting, or client DNS/proxy behavior.
- Ports are listening and local loopback checks pass, but remote access fails:
  suspect upstream firewall, provider filtering, or path/routing asymmetry.

Use [references/fault-patterns.md](references/fault-patterns.md) when the symptom is ambiguous.

### 5. Produce a report, not a dump

End with a short report containing:

1. **Executive summary**: one-paragraph conclusion
2. **Verified facts**: measured outputs only
3. **Likely root cause**: clearly labeled inference
4. **User-facing impact**: what works well, what does not
5. **Recommended next action**: smallest change with the highest signal

Prefer wording like:

- "不像服务器被封，更像本地到节点 UDP 路径不稳"
- "已确认服务正常，故障域更偏向客户端链路或协议配置"
- "这是美区解锁强的落地机，不是港台/日本原生解锁机"

## Guardrails

- Prefer short, evidence-rich tests before long all-in-one scripts.
- Separate **observed facts** from **working hypotheses**.
- Do not conclude "被通报" or "被封" without provider messages, routing evidence, or clear service impairment.
- When a protocol toggle changes user experience immediately, treat it as valuable evidence instead of noise.
- If a long script hangs or produces noisy output, salvage the high-value signals and move on.

## References

- [references/workflow.md](references/workflow.md): tool selection, command matrix, and report structure
- [references/fault-patterns.md](references/fault-patterns.md): symptom-to-cause decision aid
