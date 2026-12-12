# Reference Lab Client Onboarding & Go-Live Checklist

## 1. Pre-Onboarding Discovery & Compendium Mapping
- [ ] Assign unique `clinic_id` (`MSH-4.1`) and dedicated MLLP listener port in `clinic_onboarding_config`.
- [ ] Collect client EHR local test codes and map each test to standard **CPT** and **LOINC** codes in `lab_compendium_mapping`.
- [ ] Confirm VPN / TLS tunnel connectivity and static IP allowlisting.

## 2. Channel Provisioning (1-Click Template Cloning)
- [ ] Clone base intake template (`Clinic_A_Sunrise_Lab_Intake`) in Mirth Connect.
- [ ] Update channel name, MLLP listening port, and default `clinic_id` fallback.
- [ ] Verify no-code visual Mapper (`PID-13` -> `PID-14` callback phone) and SHA-256 MRN de-identification.

## 3. End-to-End Integration Testing (UAT)
- [ ] **Happy Path**: Send `ORM^O01` with mapped test code + valid `DG1-3` ICD-10 + unique `FT1-2` ID; verify CPT/LOINC translation.
- [ ] **Unmapped Test Code**: Send unknown local code; verify `UNMAPPED_CODE` quarantine, add mapping to database, and **Reprocess** message to recovery.
- [ ] **Claim Denial Prevention**: Send order missing `DG1-3`; verify `MISSING_ICD10` rejection.
- [ ] **Duplicate Billing Guard**: Replay identical `FT1-2` transaction ID; verify `DUPLICATE_BILLING` block.

## 4. Production Cutover & Daily Reconciliation
- [ ] Deploy channel to production and monitor Mirth Dashboard error queues.
- [ ] Run `scripts/daily_reconciliation.py` at end-of-day to reconcile `Accepted + Rejected = Total Inbound Orders`.
