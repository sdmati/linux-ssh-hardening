# Linux VM Access Control & OpenSSH Hardening Lab

![Debian 13](https://img.shields.io/badge/Debian-13-A81D33?logo=debian&logoColor=white)
![OpenSSH](https://img.shields.io/badge/OpenSSH-Hardened-0A0A0A?logo=linux&logoColor=white)
![Proxmox VE](https://img.shields.io/badge/Proxmox-VE-E57000?logo=proxmox&logoColor=white)
![Security Hardening](https://img.shields.io/badge/Focus-Linux%20Security%20%26%20Hardening-2EA44F)

Practical lab documenting secure access control, OpenSSH cryptographic hardening, least-privilege `sudo` delegation, and out-of-band hypervisor console recovery on a **Debian 13** virtual machine hosted on **Proxmox VE**.

> **Full Illustrated Report (PL, 16 pages):** Step-by-step test outputs, terminal screenshots, and bibliography are available in [docs/Konfiguracja_Dostepow_VM_Raport_PL.pdf](./docs/Konfiguracja_Dostepow_VM_Raport_PL.pdf).

---

## Implemented Controls

| Area | Configuration / Tool | Purpose |
| :--- | :--- | :--- |
| **Drop-in SSH Config** | `/etc/ssh/sshd_config.d/solvro.conf` | Keeps custom hardening policies modular without mutating package-maintainer defaults in `/etc/ssh/sshd_config`. |
| **Role- & IP-Based SSH Access** | `AllowGroups`, `Match group`, `Address` | Enforces key-only login restricted to `ssh-access`, with scoped `Match` overrides for password auth (global vs. specific source IP), `local`/`remote` TCP forwarding (`GatewayPorts`), and `X11Forwarding`. |
| **Cryptographic Hardening** | `ssh-audit`, `KexAlgorithms`, `MACs`, `HostKeyAlgorithms` | Audits offered SSH algorithms and explicitly removes NIST P-curves (`ecdh-sha2-nistp*`, `ecdsa-sha2-nistp256`) and weak SHA-1 MACs (`hmac-sha1*`). |
| **Brute-Force Mitigation** | `PerSourcePenalties`, `PerSourcePenaltyExemptList` | Enables native OpenSSH 9.8+ authentication failure rate limiting (`authfail:20s max:30s`) while exempting the trusted LAN management subnet (`192.168.174.0/24`). |
| **Least-Privilege `sudo`** | `/etc/sudoers.d/solvro`, `visudo -f` | Grants per-binary Runas permissions (`ALL=(root) /usr/sbin/shutdown`, `ALL=(solvroadmin) /usr/bin/whoami`) using absolute paths validated by `visudo`. |
| **Out-of-Band Console & Web Admin** | `serial-getty@ttyS0.service`, `qm terminal`, `cockpit.socket` | Configures Proxmox VE `serial0` console access for emergency recovery if SSH is locked out, plus systemd socket-activated Cockpit management (`:9090`). |

---

## Repository Structure

```text
.
├── configs/
│   ├── sshd_config.d/
│   │   └── solvro.conf       # Drop-in OpenSSH hardening & conditional Match rules
│   └── sudoers.d/
│       └── solvro            # Granular per-command sudoers delegation rules
├── scripts/
│   └── verify-sshd.sh        # Non-destructive syntax, crypto & per-user policy audit
├── docs/
│   └── Konfiguracja_Dostepow_VM_Raport_PL.pdf   # Full 16-page lab report (PL)
└── README.md
```

---

## Policy Verification

After applying drop-in configs, effective OpenSSH rules and `sudoers` syntax can be audited without opening external sessions:

```bash
# 1. Validate sshd drop-in syntax
sudo sshd -t

# 2. Evaluate effective Match rules for a specific user & source IP
sudo sshd -T -C user=ssh-ip-test,host=localhost,addr=192.168.174.229 \
  | grep -E '^(passwordauthentication|allowtcpforwarding|gatewayports|x11forwarding)'

# 3. Validate sudoers drop-in safely
sudo visudo -cf configs/sudoers.d/solvro

# 4. Run full verification script (including ssh-audit if installed)
./scripts/verify-sshd.sh
```

---

## Author

**Mateusz Siudy** ([@sdmati](https://github.com/sdmati)) — Teleinformatics @ Wrocław University of Science and Technology (PWr) · DevOps Section @ KN Solvro.
