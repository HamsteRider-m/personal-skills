# VPS Network Baseline

- **Generated At**: 2026-04-17 02:57:19 UTC
- **Hostname**: DMIT-wj4BRskXWH

## System

- **OS**: Debian GNU/Linux 12 (bookworm)
- **Kernel**: 6.1.0-44-amd64
- **Uptime**: up 1 week, 6 hours, 50 minutes
- **Virtualization**: kvm
- **CPU**: AMD EPYC 9654 96-Core Processor
- **vCPU**: 1
- **Memory**: 1.9Gi total / 291Mi used
- **Swap**: 1.0Gi total / 48Mi used
- **Disk /**: 20G total / 7.4G used / 12G avail

## Public Identity

- **IP**: unknown
- **Hostname**: unknown
- **City**: unknown
- **Region**: unknown
- **Country**: unknown
- **Org**: unknown
- **IP-API City**: unknown
- **IP-API Region**: unknown
- **IP-API Country**: unknown
- **ISP**: unknown
- **AS**: unknown

## Interfaces And Routing

```text
lo               UNKNOWN        127.0.0.1/8 ::1/128 
eth0             UP             154.17.9.245/32 2605:52c0:2:486e:c035:ceff:fec1:c361/64 fe80::c035:ceff:fec1:c361/64 

default via 193.41.250.250 dev eth0 onlink 

default via fe80::864:e8ff:fec2:e5f dev eth0 proto ra metric 1024 expires 74sec hoplimit 64 pref medium
```

## Resolvers

```text
nameserver 1.1.1.1
nameserver 1.0.0.1
nameserver 2606:4700:4700::1111
options timeout:1
options attempts:1
options rotate
```

## Listening Ports

```text
Netid State  Recv-Q Send-Q Local Address:Port  Peer Address:PortProcess                         
udp   UNCONN 0      0                  *:38790            *:*    users:(("xray",pid=634,fd=27)) 
udp   UNCONN 0      0                  *:39024            *:*    users:(("xray",pid=634,fd=290))
udp   UNCONN 0      0                  *:46231            *:*    users:(("xray",pid=634,fd=91)) 
udp   UNCONN 0      0                  *:37253            *:*    users:(("xray",pid=634,fd=174))
udp   UNCONN 0      0                  *:58764            *:*    users:(("xray",pid=634,fd=282))
udp   UNCONN 0      0                  *:47511            *:*    users:(("xray",pid=634,fd=286))
udp   UNCONN 0      0                  *:55744            *:*    users:(("xray",pid=634,fd=125))
udp   UNCONN 0      0                  *:33442            *:*    users:(("xray",pid=634,fd=264))
tcp   LISTEN 0      128          0.0.0.0:22         0.0.0.0:*    users:(("sshd",pid=640,fd=3))  
tcp   LISTEN 0      4096       127.0.0.1:2019       0.0.0.0:*    users:(("caddy",pid=622,fd=3)) 
tcp   LISTEN 0      4096               *:80               *:*    users:(("caddy",pid=622,fd=7)) 
tcp   LISTEN 0      128             [::]:22            [::]:*    users:(("sshd",pid=640,fd=4))  
tcp   LISTEN 0      4096               *:443              *:*    users:(("xray",pid=634,fd=3))  
```

## Service Status

```text
xray: active
caddy: active
```

## Reachability

```text
==> 1.1.1.1
2 packets transmitted, 2 received, 0% packet loss, time 1000ms
rtt min/avg/max/mdev = 1.100/1.115/1.130/0.015 ms

==> 8.8.8.8
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 0.440/0.546/0.652/0.106 ms

==> 223.5.5.5
2 packets transmitted, 2 received, 0% packet loss, time 1001ms
rtt min/avg/max/mdev = 130.367/130.424/130.481/0.057 ms

```

## HTTP Timing Probes

```text
==> https://cp.cloudflare.com/generate_204
remote_ip=104.16.132.229 connect=0.003674s tls=0.031995s starttransfer=0.050324s total=0.050366s http=204

==> https://www.cloudflare.com/cdn-cgi/trace
remote_ip=104.16.124.96 connect=0.004282s tls=0.029293s starttransfer=0.034089s total=0.034184s http=200

==> https://www.google.com/generate_204
remote_ip=142.251.152.119 connect=0.004273s tls=0.031801s starttransfer=0.035950s total=0.035997s http=204

```

## Firewall Snapshot

```text
table ip filter {
	chain ufw-before-logging-input {
	}

	chain ufw-before-logging-output {
	}

	chain ufw-before-logging-forward {
	}

	chain ufw-before-input {
		iifname "lo" counter packets 20686 bytes 2960568 accept
		ct state related,established counter packets 131996027 bytes 87137491839 accept
		ct state invalid counter packets 22253 bytes 965252 jump ufw-logging-deny
		ct state invalid counter packets 22253 bytes 965252 drop
		meta l4proto icmp icmp type destination-unreachable counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type time-exceeded counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type parameter-problem counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type echo-request counter packets 25133 bytes 1681190 accept
		udp sport 67 udp dport 68 counter packets 0 bytes 0 accept
		counter packets 1592776 bytes 93754118 jump ufw-not-local
		ip daddr 224.0.0.251 udp dport 5353 counter packets 0 bytes 0 accept
		ip daddr 239.255.255.250 udp dport 1900 counter packets 0 bytes 0 accept
		counter packets 1592776 bytes 93754118 jump ufw-user-input
	}

	chain ufw-before-output {
		oifname "lo" counter packets 20686 bytes 2960568 accept
		ct state related,established counter packets 92926437 bytes 112377913191 accept
		counter packets 10208418 bytes 837191862 jump ufw-user-output
	}

	chain ufw-before-forward {
		ct state related,established counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type destination-unreachable counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type time-exceeded counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type parameter-problem counter packets 0 bytes 0 accept
		meta l4proto icmp icmp type echo-request counter packets 0 bytes 0 accept
		counter packets 0 bytes 0 jump ufw-user-forward
	}

	chain ufw-after-input {
		udp dport 137 counter packets 43 bytes 3354 jump ufw-skip-to-policy-input
		udp dport 138 counter packets 0 bytes 0 jump ufw-skip-to-policy-input
		tcp dport 139 counter packets 97 bytes 4324 jump ufw-skip-to-policy-input
		tcp dport 445 counter packets 258 bytes 12700 jump ufw-skip-to-policy-input
		udp dport 67 counter packets 0 bytes 0 jump ufw-skip-to-policy-input
		udp dport 68 counter packets 0 bytes 0 jump ufw-skip-to-policy-input
		fib daddr type broadcast counter packets 0 bytes 0 jump ufw-skip-to-policy-input
	}

	chain ufw-after-output {
	}

	chain ufw-after-forward {
	}

	chain ufw-after-logging-input {
		limit rate 3/minute burst 10 packets counter packets 31480 bytes 1618662 log prefix "[UFW BLOCK] "
	}

	chain ufw-after-logging-output {
	}

	chain ufw-after-logging-forward {
		limit rate 3/minute burst 10 packets counter packets 0 bytes 0 log prefix "[UFW BLOCK] "
	}

	chain ufw-reject-input {
	}

	chain ufw-reject-output {
	}

	chain ufw-reject-forward {
	}

	chain ufw-track-input {
	}

	chain ufw-track-output {
		meta l4proto tcp ct state new counter packets 7750386 bytes 486381376 accept
		meta l4proto udp ct state new counter packets 2440969 bytes 348695816 accept
	}

	chain ufw-track-forward {
	}

	chain INPUT {
		type filter hook input priority filter; policy drop;
		counter packets 133656875 bytes 87236852967 jump ufw-before-logging-input
		counter packets 133656875 bytes 87236852967 jump ufw-before-input
		counter packets 705016 bytes 36385474 jump ufw-after-input
		counter packets 704618 bytes 36365096 jump ufw-after-logging-input
		counter packets 704618 bytes 36365096 jump ufw-reject-input
		counter packets 704618 bytes 36365096 jump ufw-track-input
	}

	chain OUTPUT {
		type filter hook output priority filter; policy accept;
		counter packets 103155541 bytes 113218065621 jump ufw-before-logging-output
		counter packets 103155541 bytes 113218065621 jump ufw-before-output
		counter packets 10208418 bytes 837191862 jump ufw-after-output
		counter packets 10208418 bytes 837191862 jump ufw-after-logging-output
		counter packets 10208418 bytes 837191862 jump ufw-reject-output
		counter packets 10208418 bytes 837191862 jump ufw-track-output
	}

	chain FORWARD {
		type filter hook forward priority filter; policy drop;
		counter packets 0 bytes 0 jump ufw-before-logging-forward
		counter packets 0 bytes 0 jump ufw-before-forward
		counter packets 0 bytes 0 jump ufw-after-forward
		counter packets 0 bytes 0 jump ufw-after-logging-forward
		counter packets 0 bytes 0 jump ufw-reject-forward
		counter packets 0 bytes 0 jump ufw-track-forward
	}

	chain ufw-logging-deny {
		ct state invalid limit rate 3/minute burst 10 packets counter packets 6165 bytes 316213 return
```
