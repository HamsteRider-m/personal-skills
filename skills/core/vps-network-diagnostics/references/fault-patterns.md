# Fault Patterns

Use this file when the raw outputs are noisy and you need a disciplined way to turn symptoms into likely causes.

## Pattern 1: "Server looks healthy, but user says everything is slow"

Typical evidence:

- service is running
- ports are listening
- node can download quickly by itself
- unlock and IP identity are normal

Most likely causes:

- client-to-node routing problem
- UDP/XUDP instability
- local ISP shaping
- client DNS or browser-side behavior

Best next step:

- compare TCP and UDP transports
- disable UDP/XUDP first if stability matters more than peak speed
- run `nexttrace` toward user-relevant destinations

## Pattern 2: "Turning off UDP makes it faster"

Typical evidence:

- browsing improves right after disabling UDP
- node-side health remains normal
- no provider abuse evidence

Most likely causes:

- UDP path instability between client and node
- MTU mismatch or fragmentation
- middlebox/ISP interference with UDP or QUIC

Do not jump to:

- "the server was reported"
- "the VPS is bad"

Best next step:

- keep UDP disabled while validating baseline stability
- inspect `xudp`/`quic` settings
- use packet-path tools only if the user needs deeper proof

## Pattern 3: "Streaming and AI work, but some registration or edit actions fail"

Typical evidence:

- Netflix / Disney+ / ChatGPT / Claude work
- Spotify registration or Wikipedia editability fails

Most likely causes:

- IP quality is mixed, not fully pristine
- site-specific trust model or abuse heuristics

Best next step:

- describe the IP as usable but not perfect
- match the node to suitable workloads rather than chasing zero-noise purity

## Pattern 4: "Remote users cannot connect, but local checks pass"

Typical evidence:

- service is active
- localhost or same-host curl succeeds
- remote access fails or times out

Most likely causes:

- upstream firewall or security group
- provider-side filtering
- asymmetric path issue

Best next step:

- verify public listeners with `ss -lntup`
- test from an external probe
- inspect firewall rules and provider controls

## Pattern 5: "Route to one CN destination is great, another is mediocre"

Typical evidence:

- one destination uses strong backbone path
- another takes a different upstream or longer detour

Most likely causes:

- destination-specific routing
- carrier and interconnect differences

Best next step:

- avoid over-generalizing from a single target
- present route quality as destination-specific

## Pattern 6: "User suspects ban / abuse / report"

Only treat this as likely when you have hard evidence such as:

- provider ticket or abuse notice
- null route / port black-hole behavior
- abrupt outbound restrictions
- consistent failures tied to IP reputation systems

Weak evidence:

- user feels slow
- one or two sites buffer
- UDP toggle changes performance

Weak evidence should push you toward path or protocol hypotheses first.
