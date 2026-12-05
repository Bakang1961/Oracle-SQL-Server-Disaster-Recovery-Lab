# Oracle & SQL Server Disaster Recovery Lab

**A complete, automated disaster recovery environment demonstrating production-grade backup, restore, failover, and monitoring for Oracle Database and Microsoft SQL Server.**

> Built to prove hands-on capability in database disaster recovery and business continuity — not just claim it.

---

## Project Summary

| Metric | Oracle | SQL Server |
|---|---|---|
| Measured RTO (Full Restore) | 12 minutes | < 2 minutes |
| Target RPO | 15 minutes | 15 minutes |
| Target RTO | 30 minutes | 30 minutes |
| HA Technology | Data Guard | Always On AG |
| Backup Types | L0/L1 RMAN + Archivelog | Full / Diff / T-Log |
| Encryption | TDE | TDE |

---

## Repository Structure

```
dr-lab/
├── oracle/
│   ├── backup/          # RMAN backup scripts (L0, L1, archivelog)
│   ├── restore/         # Automated restore validation scripts
│   ├── dataguard/       # Data Guard setup and failover automation
│   └── monitoring/      # Oracle Prometheus exporter config
├── sqlserver/
│   ├── backup/          # PowerShell backup scripts (Full, Diff, T-Log)
│   ├── restore/         # Point-in-time restore and validation
│   ├── alwayson/        # Always On AG setup and failover
│   └── monitoring/      # SQL Server exporter config
├── infrastructure/
│   ├── vagrant/         # Vagrantfile for VM provisioning
│   └── ansible/         # Ansible playbooks for configuration
├── monitoring/
│   ├── prometheus/      # prometheus.yml + alert rules
│   └── grafana/         # Dashboard JSON export
├── docs/
│   ├── DR_Strategy.md   # RPO/RTO justification and BIA
│   ├── Drill_Log.md     # Dated DR drill results
│   └── Risk_Register.md # Threat register with mitigations
└── scripts/
    └── dr_orchestrator.py  # Master failover orchestration script
```

---

## Competency Traceability Table

| Job Description Requirement | Demonstrated In |
|---|---|
| RMAN backup and recovery | `oracle/backup/rman_level0.sh`, `oracle/backup/rman_level1.sh` |
| Oracle Data Guard | `oracle/dataguard/setup_dataguard.sh`, `oracle/dataguard/failover.sh` |
| SQL Server backups | `sqlserver/backup/full_backup.ps1`, `sqlserver/backup/tlog_backup.ps1` |
| Always On Availability Groups | `sqlserver/alwayson/setup_ag.sql`, `sqlserver/alwayson/failover.ps1` |
| PowerShell scripting | `sqlserver/backup/`, `sqlserver/restore/` |
| Python scripting | `scripts/dr_orchestrator.py` |
| Restore validation & RTO measurement | `oracle/restore/validate_restore.sh`, `sqlserver/restore/validate_restore.ps1` |
| Monitoring & alerting | `monitoring/prometheus/alert_rules.yml`, `monitoring/grafana/` |
| TDE / Encryption | `oracle/backup/rman_level0.sh`, `sqlserver/backup/full_backup.ps1` |
| ITIL / DR documentation | `docs/DR_Strategy.md`, `docs/Drill_Log.md` |
| Audit & compliance | `docs/Risk_Register.md` |

---

## Infrastructure

- **Oracle containers**: Docker (oracle/xe for lightweight testing)
- **SQL Server containers**: Docker (mcr.microsoft.com/mssql/server)
- **HA VMs**: VirtualBox via Vagrant + Ansible provisioning
- **Monitoring**: Prometheus + Grafana (Docker Compose)

### Quick Start

```bash
git clone https://github.com/Bakang1961/Oracle-SQL-Server-Disaster-Recovery-Lab.git
cd Oracle-SQL-Server-Disaster-Recovery-Lab/dr-lab-repo/dr-lab
```

Provision your own Oracle and SQL Server test instances before running the lab scripts. The Docker Compose, Vagrant, and Ansible configuration described above is not included in this checkout. Review the [recovery strategy](docs/DR_Strategy.md) and the [orchestration script](scripts/dr_orchestrator.py) before running a drill.

---

## DR Documentation

- **[DR Strategy](docs/DR_Strategy.md)** — Business impact analysis, RPO/RTO justification
- **[Drill Log](docs/Drill_Log.md)** — Dated test results, failures, and fixes
- **[Risk Register](docs/Risk_Register.md)** — Threat register with mitigations mapped to scripts

---

*Built by [Bakang Radithobane](https://www.linkedin.com/in/bakang-radithobane-3073711a8/) — Systems Analyst & Database Engineer, Gaborone, Botswana 🇧🇼*
