# VPS Network Diagnostics Report

- **Target**: `root@154.17.9.245`
- **Generated At**: 2026-04-17 02:57:19 UTC
- **Hostname**: DMIT-wj4BRskXWH

## Executive Summary

This run collected baseline host facts together with unlock, throughput, and route signals. Treat the findings below as measured evidence; any root-cause phrasing should be read as a best-effort inference from those results.

## Verified Facts

- Public IP: `unknown`
- Provider / Org: unknown
- Geo: unknown, unknown
- Baseline CPU: AMD EPYC 9654 96-Core Processor
- Baseline Memory: 1.9Gi total / 291Mi used
- Baseline Disk: 20G total / 7.4G used / 12G avail
- xray status: `active`
- YABS CPU: AMD EPYC 9654 96-Core Processor
- YABS RAM: 1.9 GiB
- YABS Disk: 19.6 GiB
- YABS Distro: Debian GNU/Linux 12 (bookworm)
- YABS Kernel: 6.1.0-44-amd64

## Unlock Snapshot

- Unlock script skipped or did not produce parseable summary lines.

## Route Snapshot

- `223.5.5.5`: CN2 marker seen | last visible hop: `[93;1m9 [0;22m  [37;1m101.95.209.222 [0;22m [92;1mAS4812  [0;22m [92;1m[CHINANET-SH]   [0;22m [37;1m中国[0;22m [37;1m上海[0;22m [37;1m[0;22m [37;1m[0;22m chinatelecom.cn  电信`
- `119.29.29.29`: no obvious CN2 marker | last visible hop: `[93;1m16[0;22m  [37;1m62.115.208.33  [0;22m [92;1mAS1299  [0;22m [92;1m[ARELION-NET]   [0;22m [37;1m瑞典[0;22m [37;1m斯科讷省[0;22m [37;1m玛尔摩[0;22m [37;1m[0;22m arelion.com `

## YABS fio Excerpts

```text
Processor  : AMD EPYC 9654 96-Core Processor
CPU cores  : 1 @ 2396.398 MHz
RAM        : 1.9 GiB
Swap       : 1024.0 MiB
Disk       : 19.6 GiB
Distro     : Debian GNU/Linux 12 (bookworm)
Kernel     : 6.1.0-44-amd64
Preparing system for disk tests...[0KGenerating fio test file...[0KRunning fio random mixed R+W disk test with 4k block size...[0KRunning fio random mixed R+W disk test with 64k block size...[0KRunning fio random mixed R+W disk test with 512k block size...[0KRunning fio random mixed R+W disk test with 1m block size...[0Kfio Disk Speed Tests (Mixed R/W 50/50) (Partition /dev/vda1):
```

## Artifacts

- baseline: `baseline.md`
- unlock: `unlock-media.txt`
- yabs: `yabs.txt`
- route 223.5.5.5: `route-223-5-5-5.txt`
- route 119.29.29.29: `route-119-29-29-29.txt`
