# PesaPap Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

## Project Summary
End-to-end growth analytics, SQL reporting, customer segmentation (RFM and cohort retention), and A/B experiment evaluation for **PesaPap**, a Kenyan digital-payments startup. Using synthetic operational data (`seed 77`), this project validates data integrity, computes core growth KPIs, answers business questions `a–h` in SQLite, and evaluates whether to roll out a simplified onboarding screen (Variant B).

## Dataset & Schema
All datasets are generated reproducibly via `generate_data.py` (`seed 77`):

* **`users` (`users.csv`)** — Registered user profiles (`3,000` rows).
  * **Primary Key:** `user_id`
  * **Columns:** `user_id`, `signup_date`, `county`, `acquisition_channel`
* **`transactions` (`transactions.csv`)** — Payment transaction log (`12,000` raw rows; `8,263` valid post-signup transactions retained after excluding `3,737` pre-signup records).
  * **Primary Key:** `txn_id`
  * **Foreign Key:** `user_id` $\rightarrow$ `users(user_id)`
  * **Columns:** `txn_id`, `user_id`, `txn_date`, `product`, `amount`
* **`experiment` (`experiment.csv`)** — Onboarding A/B test assignment and conversion outcome (`3,000` rows).
  * **Primary Key:** `user_id`
  * **Foreign Key:** `user_id` $\rightarrow$ `users(user_id)`
  * **Columns:** `user_id`, `group` (`A` = Control, `B` = Simplified Onboarding), `converted` (`0`/`1`)

## How to Run
1. Install dependencies:
   ```bash
   pip install -r requirements.txt
