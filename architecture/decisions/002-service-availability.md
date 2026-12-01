# ADR 002 — Two proxies and two backends, no shared writable storage

Status: accepted for lab; runtime validation pending.

HAProxy uses application-level HTTP checks, Keepalived moves an IPv4 VIP on a shared L2 segment, nginx returns a node identifier and a static synthetic record. Both guests perform both roles to avoid extra VMs. A failed backend can be bypassed without moving the VIP; a failed proxy or VM requires VIP migration. This is not Windows Failover Clustering or a fenced cluster. A network split may produce two VIP owners. Shared writable data would require a separate consistency design; only static copies and an integrity-checked backup are included.
