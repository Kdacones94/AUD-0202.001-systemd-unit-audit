category: Boot & Init (systemd)
script number: AUD-0202.001

# AUD-0202.001: systemd-unit-audit

## Project Summary
Audits active and enabled states of target systemd units and exits with monitoring status codes. Distributed as a named Git submodule (`submodules/AUD-0202.001-systemd-unit-audit`) within [`Kdacones94/Debian-Systemd-Example-Services`](https://github.com/Kdacones94/Debian-Systemd-Example-Services.git) for Debian 13 (Trixie).

## Package Dependencies
Required Debian packages for this submodule and runtime service:

| Package | Role & Purpose |
| :--- | :--- |
| `systemd` | Required runtime/tooling package for `AUD-0202.001` |
| `coreutils` | Required runtime/tooling package for `AUD-0202.001` |

## Directory Structure
```text
submodules/AUD-0202.001-systemd-unit-audit/
├── bin/
│   └── AUD-0202.001-systemd-unit-audit.sh          # Main idempotent administration script
├── systemd/
│   ├── AUD-0202.001-systemd-unit-audit.service     # Hardened oneshot systemd service unit
│   └── AUD-0202.001-systemd-unit-audit.timer       # Recurring systemd timer unit
├── metadata/
│   ├── manifest.json             # Submodule metadata and dependencies
│   └── MANIFEST.sha256           # SHA-256 checksums of repository files
├── .env.example                  # Default environment variable template
├── .gitignore                    # Git ignore patterns
├── CHANGELOG.md                  # Release changelog
├── LICENSE                       # MIT License
└── README.md                     # Submodule documentation
```

## File Descriptions & Target Locations
| Repository File | Installed Path on Debian | Purpose |
| :--- | :--- | :--- |
| `bin/AUD-0202.001-systemd-unit-audit.sh` | `/usr/local/sbin/AUD-0202.001-systemd-unit-audit.sh` | Idempotent Bash script (`0750`). |
| `systemd/AUD-0202.001-systemd-unit-audit.service` | `/etc/systemd/system/AUD-0202.001-systemd-unit-audit.service` | Hardened `oneshot` service (`0644`). |
| `systemd/AUD-0202.001-systemd-unit-audit.timer` | `/etc/systemd/system/AUD-0202.001-systemd-unit-audit.timer` | Recurring `systemd` timer (`*:0/15:00`, `0644`). |
| `.env.example` | `/etc/default/AUD-0202.001-systemd-unit-audit` | Configuration overrides (`0640`). |

## Setup Instructions
```bash
git submodule add https://github.com/Kdacones94/AUD-0202.001-systemd-unit-audit.git submodules/AUD-0202.001-systemd-unit-audit
sudo install -m 0750 bin/AUD-0202.001-systemd-unit-audit.sh /usr/local/sbin/
sudo install -m 0640 .env.example /etc/default/AUD-0202.001-systemd-unit-audit
sudo install -m 0644 systemd/AUD-0202.001-systemd-unit-audit.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now AUD-0202.001-systemd-unit-audit.timer
```
