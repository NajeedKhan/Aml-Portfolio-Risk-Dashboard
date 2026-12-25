# AML Portfolio Risk Dashboard (SQL · Excel · Power BI)

An end-to-end **Anti-Money Laundering (AML) transaction monitoring and triage dashboard** built on the synthetic **SAML-D** dataset (~9.5M simulated transactions, ~0.10% laundering rate). Designed with an executive compliance aesthetic to help investigators separate **high-dollar risk exposure** from **high-volume noise**.

---

## Dashboard Preview

### Page 1: Executive Triage
![Page 1: Executive Triage](Images/page1-executive-triage.PNG)
- **KPIs:** $400.72M Total Flagged Amount | $324.51M Tier 1 Exposure | 10K Flagged Txs | 10M Total Transactions | **80.98% Tier 1 Exposure Share**
- **Key Insight:** *Over-Invoicing* accounts for just **54 flagged transactions** yet drives **$261.14M** in exposure—highlighting why count-based alert queues miss the biggest financial risk.

### Page 2: Rails, FX & Corridors
![Page 2: Rails, FX & Corridors](Images/page2-rails-fx-corridors.PNG)
- **Key Insights:**
  - **Domestic | Same-Currency** shows the sharpest ticket-size anomaly (~$52K avg flagged vs. ~$8.5K avg normal).
  - **Cross-Border | Same-Currency** carries the highest laundering rate (**0.93%**).
  - **UK Pounds** dominates flagged exposure across payment rails, led by Debit Card ($111.7M), Cheque ($78.2M), and ACH ($71.2M).

### Page 3: Velocity & Top Senders
![Page 3: Velocity & Top Senders](Images/page3-velocity-top-senders.PNG)
- **Key Insight:** Flagged transaction volume peaks sharply during specific hours (08:00, 11:00, 13:00, 17:00, and 23:00), paired with an actionable investigator shortlist of the top 10 highest-exposure sender accounts.

---

## Tech Stack & Data Pipeline
- **SQL:** Aggregations, corridor classification, and Tier 1 / Tier 2 / Tier 3 risk triage logic.
- **Excel:** Processed, lightweight star-schema fact tables (`fact_typology_triage`, `fact_corridor_friction`, `fact_channel_currency`, `fact_hourly_velocity`, `fact_top_senders`).
- **Power BI:** Custom executive theme (`Segoe UI`, `#1B2A41` navy, `#C0392B` crimson, `#E67E22` amber, `#1E40AF` steel blue), DAX measures (including `ISINSCOPE` total suppression for non-additive columns), and interactive tooltips.

---

## Repository Structure
- `/dashboard` — Power BI `.pbix` file
- `/sql` — SQL transformation and risk-tiering scripts
- `/data` — Processed Excel workbook containing the 5 aggregated fact tables
- `/images` — High-resolution dashboard page previews

---

## Dataset
- **Source:** Synthetic AML (SAML-D) on Kaggle (~950 MB raw; excluded from GitHub due to file-size limits)
- **Link:** (https://www.kaggle.com/datasets/berkanoztas/synthetic-transaction-monitoring-dataset-aml)
- **Repo Data:** Lightweight summarized fact tables used by SQL and Power BI are included in `/data` (where under GitHub's 100 MB file limit).

---

## Disclaimer
> This project uses the **synthetic SAML-D dataset** (~9.5M simulated transactions, ~0.10% laundering rate) for portfolio and educational purposes only. It contains no real customer, banking, or KYC/EDD data.
