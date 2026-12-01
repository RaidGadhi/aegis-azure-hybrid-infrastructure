#!/usr/bin/env bash
# Run only on a disposable Linux node, from its hypervisor console.
set -euo pipefail
[[ $EUID == 0 && $# == 2 ]] || { echo "Usage: sudo $0 LAB_IPV4_CIDR SECONDS"; exit 2; }
[[ $(hostname -s) =~ ^aegis-node[12]$ ]] || { echo 'Not an AEGIS node'; exit 2; }
lan=$(python3 -c 'import ipaddress,sys; n=ipaddress.IPv4Network(sys.argv[1]); assert n.prefixlen>=16 and n.is_private; print(n)' "$1")
[[ $2 =~ ^[0-9]+$ ]] && (( 10#$2 >= 30 && 10#$2 <= 3600 )) || { echo 'Use 30-3600 seconds'; exit 2; }
if nft list table inet aegis_isolation >/dev/null 2>&1; then echo 'Isolation already active'; exit 1; fi
# Schedule rollback BEFORE installing the rules; unique unit avoids stale timers.
unit="aegis-rollback-$(date +%s)"
systemd-run --unit="$unit" --on-active="${2}s" /usr/sbin/nft delete table inet aegis_isolation
systemctl is-active --quiet "$unit.timer"
nft -f - <<RULES
table inet aegis_isolation {
  chain output {
    type filter hook output priority -5; policy accept;
    oifname "lo" return
    ip daddr $lan return
    counter reject
  }
}
RULES
nft list table inet aegis_isolation
echo "Rollback: nft delete table inet aegis_isolation (timer: $unit.timer)"
