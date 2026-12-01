# Deploy the local service pair

Use two fresh Ubuntu 24.04 LTS servers, not an existing production system. The playbook replaces HAProxy configuration and the default nginx listener. Set static IPv4 addresses with your hypervisor or Ubuntu networking configuration; do not change the workstation adapter blindly. Example 192.168.56.0/24: node1 .11, node2 .12, unused VIP .50, controller .1. Provide outbound internet via NAT for package installation and Arc. Keep administrative SSH accessible from the controller even when the internet is unavailable. Ensure node-to-node IPv4 protocol 112 (VRRP), TCP/8080, and client TCP/80 are permitted; restrict SSH to the management subnet. No public port forwarding. Both guests and client must be on a network that permits gratuitous ARP/VIP movement. Hyper-V may require MAC spoofing for nested scenarios; check hypervisor policy rather than weakening security globally.

On both VMs: install openssh-server and Python 3, add your SSH public key to a sudo-capable account. On the controller:

```bash
cp ansible/inventory.example.yml ansible/inventory.yml
# Edit interface per `ip -br addr` and all example addresses/user.
ansible -i ansible/inventory.yml aegis -m ping
ansible-playbook -i ansible/inventory.yml ansible/site.yml --ask-become-pass
curl -fsS http://192.168.56.50/health
curl -fsS http://192.168.56.50/record.json
```

If passwordless sudo is configured for this disposable lab, omit `--ask-become-pass`. SSH host keys remain checked. Run a second playbook pass to inspect idempotency. Check `ip -br addr`, `systemctl status nginx haproxy keepalived aegis-health.timer`, `journalctl -t aegis-health`, and `ss -lntp`. Confirm exactly one VIP owner. Repeated health requests should show both node identities when both healthy. Check record checksum on both nodes.

If the VIP is unreachable, verify L2 connectivity, route, unused address, VRRP peers/interface, `journalctl -u keepalived`, and host firewall. If both own the VIP, stop Keepalived on the second node from console and resolve the partition before restarting. Rollback: destroy disposable VMs or restore their pre-deployment snapshots; the playbook is not intended to restore arbitrary existing service configuration.
