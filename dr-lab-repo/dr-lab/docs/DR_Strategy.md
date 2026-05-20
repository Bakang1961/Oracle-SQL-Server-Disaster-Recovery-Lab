# DR Strategy Document
**Author:** Bakang Radithobane  
**Version:** 1.0  
**Last Updated:** 2024-11-01

---

## 1. Business Impact Analysis

| Database | Business Function | Max Tolerable Downtime | Data Loss Tolerance |
|---|---|---|---|
| Oracle ORCL | Core transactional data | 30 minutes | 15 minutes |
| SQL Server PROD | Reporting & operational | 30 minutes | 15 minutes |

## 2. RPO / RTO Justification

**RPO: 15 minutes**  
Archivelog shipping (Oracle) and transaction log backups (SQL Server) run every 15 minutes. This limits data loss to a maximum of one log shipping interval.

**RTO: 30 minutes**  
Measured restore times: Oracle full restore = 12 minutes. SQL Server point-in-time = <2 minutes. The remaining window covers health checks, connection reconfiguration, and application validation.

## 3. Recovery Tiers

| Tier | Scenario | Recovery Method | Target RTO |
|---|---|---|---|
| 1 | Single tablespace corruption | RMAN tablespace restore | 5 min |
| 2 | Full database loss | RMAN full restore + archivelog | 12 min |
| 3 | Primary site failure | Data Guard / Always On failover | 30 min |
| 4 | Ransomware / complete loss | Offsite backup restore | 4 hours |

## 4. Roles & Responsibilities

| Role | Responsibility |
|---|---|
| DBA On-Call | Declare DR, initiate failover script |
| Infrastructure | VM/network reconfiguration |
| Application Lead | Connection string updates, smoke tests |

---
*All controls mapped to scripts in the repository traceability table.*
