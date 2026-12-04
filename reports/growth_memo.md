# Growth Analytics Memo: PesaPap Onboarding Experiment & KPI Review

**To:** Head of Growth, PesaPap  
**From:** Growth Data Analytics  
**Subject:** Q1–Q2 2026 Performance Scorecard & Simplified Onboarding Rollout Recommendation  

## Result
In the onboarding A/B experiment ($N = 3,000$ users randomized across control **Group A** and simplified onboarding **Group B**), **Group B achieved a 13.81% conversion rate** (215 / 1,557 users) compared to **10.46%** in **Group A** (151 / 1,443 users). This represents an absolute lift of **+3.34 percentage points** and a **+31.96% relative lift** ($\chi^2 = 7.8197$, $p = 0.0052$; 95% CI: $[+1.01\text{ pp}, +5.67\text{ pp}]$). Randomization checks confirm balanced assignment across counties and acquisition channels. Across the broader platform, **2,716** of 3,000 registered users (**90.53%**) completed **8,263** valid post-signup transactions totaling **KES 10,956,778** (AOV: **KES 1,326**).

## Impact
Rolling out the simplified onboarding screen across all new signups is projected to increase onboarding conversions by **+3.34 percentage points** (**+31.96% relative gain**). Applied to a cohort of 3,000 new users, this lift translates into approximately **100 additional converted users** per 3,000 signups. Given an average valid transaction volume of **KES 3,652** per registered user (**KES 4,034** per active user), improving top-of-funnel onboarding completion directly expands downstream transaction volume across core payment rails.

## Recommendation
**Roll out the simplified onboarding flow (Variant B) to 100% of new PesaPap users**, paired with two immediate follow-ups:
1. **Enforce signup timestamp validation in production logging:** Data validation uncovered **3,737 transactions (31.14% of raw records, KES 5,022,531)** dated before user `signup_date`; engineering should enforce event-order constraints (`txn_date >= signup_date`) at ingestion.
2. **Pair onboarding rollout with Month-1 retention nudges:** Target **Recent / Promising** and **At Risk** RFM segments with automated prompts on core products such as **Send Money** and **Bill Pay** to sustain repeat usage after initial conversion.

## Caveats
* **Synthetic Data & Pre-Signup Anomalies:** Analysis relies on a synthetic dataset (`seed 77`), where independent date generation created **3,737 pre-signup transactions** (KES 5,022,531) that were excluded from behavioral KPIs, RFM scoring, and cohort retention tables.
* **Short-Term Conversion vs. Long-Term LTV:** The experiment measured initial onboarding `converted` status rather than 90-day retention or net transaction margin; post-rollout monitoring should verify that newly converted Variant B users retain at rates comparable to Group A.
* **Right-Censored Recent Cohorts:** Later signup cohorts (March–April 2026) have fewer elapsed months of observation through June 2026, leaving multi-month retention cells incomplete.
