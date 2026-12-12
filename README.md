# Reference Lab Client Onboarding & Order Intake Hub

A multi-clinic HL7 v2.5 order intake (`ORM^O01`), test compendium translation (Local Codes -> Standard CPT & LOINC), and revenue-cycle protection hub built on **Mirth Connect (NextGen Connect)**, **MySQL 8.0**, and **Python**.

## Business Problem & Architecture
Commercial reference laboratories onboard dozens of outpatient clinics running disparate EHRs. Each clinic sends proprietary local order codes and varying message structures. This integration hub standardizes onboarding and protects downstream LIS and billing pipelines:

1. **Template-Based 1-Click Clinic Onboarding**: Rapidly provision new clinic MLLP endpoints (`6681`, `6682`, etc.) by cloning standardized Mirth channels rather than writing custom code per client.
2. **Test Compendium Translation (CPT & LOINC)**: Dynamically translates clinic-specific `OBR-4` local codes into industry-standard CPT billing codes and LOINC clinical codes via MySQL lookup tables.
3. **Zero-Data-Loss Exception Quarantine & Reprocessing**: Unmapped codes (`UNMAPPED_CODE`) are quarantined in Mirth without dropping orders; analysts simply update the compendium table and trigger **Reprocess** to recover queued orders.
4. **Revenue-Cycle & Compliance Guardrails**:
   - **Claim Denial Prevention**: Enforces mandatory ICD-10 diagnosis codes (`DG1-3.1`) prior to lab acceptance.
   - **Idempotent Billing Guard**: Enforces uniqueness on `FT1-2` transaction IDs to prevent duplicate billing on network retries.
   - **HIPAA De-Identification**: Hashes patient MRNs (`PID-3.1`) via SHA-256 prior to database persistence.
5. **Daily Order Funnel Reconciliation**: Automated Python script (`scripts/daily_reconciliation.py`) reconciles `Accepted + Rejected = Total Inbound` across all onboarded clinics.

## Repository Structure
- `docker-compose.yml` — Containerized Mirth Connect (`8446`) and MySQL (`3310`) stack.
- `sql/init_lab_compendium.sql` — Database schema, CPT/LOINC compendium mappings, exception logs, and reconciliation SQL view.
- `mirth-channels/` — Exported Mirth Connect channel XML configurations (`Clinic_A` & `Clinic_B`).
- `scripts/daily_reconciliation.py` — End-of-day order funnel and exception triage script.
- `docs/Clinic_Onboarding_Checklist.md` — Standardized client onboarding SOP checklist.

## Quick Start
```bash
docker-compose up -d
python scripts/daily_reconciliation.py
```
