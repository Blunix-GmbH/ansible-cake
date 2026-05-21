#!/usr/bin/env python3
import json
import sys
from collections import defaultdict


customer_short = "blu"

# Load Terraform output JSON from stdin
try:
    raw = sys.stdin.read()
    data = json.loads(raw)
except Exception as e:
    sys.stderr.write(f"Failed to read/parse JSON from stdin: {e}\n")
    sys.exit(1)

if not data or data == {}:
    sys.stderr.write("No Terraform outputs: got empty JSON input\n")
    sys.exit(1)

prov = data.get("host_provider", {}).get("value", {}) or {}
ip = data.get("host_ip_map", {}).get("value", {}) or {}
mesh = data.get("mesh_ip_map", {}).get("value", {}) or {}
ip6 = data.get("host_ipv6_map", {}).get("value", {}) or {}

# Static list of expected hosts to keep inventory complete even if Terraform did not build them
expected_hosts = {
    # util stack
    customer_short + "-util-prod-gateway-1",
    customer_short + "-util-prod-gateway-2",
    customer_short + "-util-prod-backup-1",
    customer_short + "-util-prod-backup-2",
    customer_short + "-util-prod-monitoring-1",
    customer_short + "-util-prod-monitoring-2",
    customer_short + "-util-prod-log-1",
    customer_short + "-util-prod-git-1",
    customer_short + "-util-prod-gitci-1",
    customer_short + "-util-prod-deploy-1",
    # app example host(s)
    customer_short + "-tools-prod-web-1",
    customer_short + "-www-prod-lb-1",
    customer_short + "-www-prod-lb-2",
    customer_short + "-www-prod-web-1",
    customer_short + "-www-prod-web-2",
    customer_short + "-www-prod-web-3",
    customer_short + "-www-prod-web-4",
    customer_short + "-www-prod-nfs-1",
    customer_short + "-www-prod-nfs-2",
    customer_short + "-www-prod-db-1",
    customer_short + "-www-prod-db-2"
}

# Include any hosts known from Terraform plus the expected static list
hosts_all = sorted(set(prov.keys()) | expected_hosts)
# Dummy address counters for missing hosts (documentation ranges)
# 192.0.2.5 and upward
dummy_v4 = 5
# 2001:db8::5 and upward
dummy_v6 = 5

def norm(h: str) -> str:
    """Normalize host to group name."""
    if h.startswith(customer_short + "-util-prod-"):
        h = h.replace(customer_short + "-util-prod-", "util_")
    return h.replace("-", "_")

out = []

# Per-host sections
for h in hosts_all:
    host_ip = ip.get(h)
    if not host_ip:
        host_ip = f"192.0.2.{dummy_v4}"
        dummy_v4 += 1

    host_ip6 = ip6.get(h)
    if not host_ip6:
        host_ip6 = f"2001:db8::{dummy_v6}"
        dummy_v6 += 1
    mesh_ip = mesh.get(h) or ""
    out.append(f"[{norm(h)}]")
    out.append(
        f"{h} "
        f"ansible_host={host_ip} "
        f"nic_pub_ip4={host_ip} "
        f"nic_pub_ip6=\"{host_ip6}\" "
        f"nic_mesh_ip4={mesh_ip} "
#        "ansible_user=root "
#        "ansible_python_interpreter=/usr/bin/python3 "
#        "ansible_ssh_common_args='-o StrictHostKeyChecking=no'"
    )
    out.append("")

# util role groups (util_log, util_backup, etc.)
util_by_role = defaultdict(list)
for h in hosts_all:
    if not h.startswith(customer_short + "-util"):
        continue
    n = norm(h)
    role = "_".join(n.split("_")[:-1])
    if not role:
        continue
    util_by_role[role].append(n)

# util group (children are role groups, not individual hosts)
util_roles = sorted(util_by_role.keys())
if util_roles:
    out.append("[util:children]")
    out.extend(util_roles)
    out.append("")

for g, members in sorted(util_by_role.items()):
    out.append(f"[{g}:children]")
    out.extend(sorted(set(members)))
    out.append("")

# Level4 groups (blu_www_prod_web, blu_dev_prod_web, etc.)
lvl4 = defaultdict(list)
for h in hosts_all:
    if h.startswith(customer_short + "-util"):
        continue
    key = "_".join(h.split("-")[:4]).replace("-", "_")
    lvl4[key].append(norm(h))

for g, members in sorted(lvl4.items()):
    out.append(f"[{g}:children]")
    out.extend(sorted(members))
    out.append("")

# Level3 groups (blu_www_prod, blu_dev_prod, etc.)
lvl3 = defaultdict(list)
for h in hosts_all:
    if h.startswith(customer_short + "-util"):
        continue
    key = "_".join(h.split("-")[:3]).replace("-", "_")
    lvl3[key].append("_".join(h.split("-")[:4]).replace("-", "_"))

for g, members in sorted(lvl3.items()):
    out.append(f"[{g}:children]")
    out.extend(sorted(set(members)))
    out.append("")

# Provider groups
hcloud = sorted(norm(h) for h in hosts_all if prov.get(h) == "hcloud")
ionos = sorted(norm(h) for h in hosts_all if prov.get(h) == "ionos")
proxmox = sorted(norm(h) for h in hosts_all if prov.get(h) == "proxmox")
if hcloud:
    out.append("[hcloud:children]")
    out.extend(hcloud)
    out.append("")
if ionos:
    out.append("[ionos:children]")
    out.extend(ionos)
    out.append("")
if proxmox:
    out.append("[proxmox:children]")
    out.extend(proxmox)
    out.append("")

# Emit inventory to stdout
sys.stdout.write("\n".join(out) + "\n")
