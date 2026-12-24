<div align="center">

# ☕ Bakery & Cafe Analytics
### End-to-End Business Intelligence, SQL Analytics & Statistical Modeling

[![SQL Server](https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](sql/)
[![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](AbdallahRady.pbix)
[![Status](https://img.shields.io/badge/Status-Completed-2EA44F?style=for-the-badge)](#)
[![Author](https://img.shields.io/badge/Author-Abdallah_Rady-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/abdallah-rady-747755436/)

**Transforming multi-branch bakery & cafe transactions into executive KPIs, customer segmentation, A/B testing insights, and interactive Power BI storytelling.**

[Executive KPIs](#-executive-kpis) • [Dashboard Preview](#-dashboard-preview) • [Key Insights](#-key-findings--insights) • [Playbook](#-actionable-recommendations-what-drives-growth) • [SQL Pipeline](#-sql-modules-breakdown)

</div>

---

## 📌 Executive KPIs

| Metric | Value | Context |
| :--- | :---: | :--- |
| **Total Revenue** | **6.36M** | Exact table total: **6,355,995.00** (vs. **3.10M** LY) |
| **YoY Growth** | **104.9%** | Strong year-over-year expansion |
| **Total Orders** | **34K** | Table sum: **33,950** completed orders |
| **Units Sold** | **114K** | Total menu volume across all categories |
| **Average Order Value (AOV)** | **187.22** | Revenue per order across channels |
| **Customers & Avg Spend** | **2K** / **2.58K** | VIP revenue share: **22.8%** |

---

## 🏗️ Project Architecture

```text
  [ Raw CSV Extracts ]
           │
           ▼  (01_schema_and_load.sql)
  [ SQL Server: BakeryCafeDB ] ─── 6 Relational Tables (branches, customers, products, employees, orders, order_items)
           │
           ▼  (02_quality_indexes_and_stats.sql)
  [ Quality & Performance ] ────── Reconciliation, Covering Indexes & IO/TIME Stats
           │
           ├──► (03_analysis_queries.sql) ────────► 34 Deduplicated Business Queries (Q1–Q34)
           ├──► (04_ab_testing_and_statistics.sql) ► IQR, STDEV, NTILE Segmentation & A/B Tests
           │
           ▼  (05_powerbi_views.sql)
  [ Semantic Reporting Views ] ──── Clean Views for Power BI Modeling (no SELECT *)
           │
           ▼
  [ Power BI Interactive Dashboard ] ─── Executive Overview • Customer Intelligence • Menu & Timing



  🖥️ Dashboard PreviewPage 1 — Executive OverviewPage 2 — Customer Intelligence🔍 Key Findings & InsightsGeographic & Branch Concentration: Cairo leads with 3.6M revenue, followed by Giza (2.0M) and Alexandria (0.8M). Top branches are BF Maadi (838K), BF New Cairo (823K), and BF Zamalek (742K), while BF Gleem (238K) trails significantly.Channel Mix: In-Store (2.6M, 42%) and Delivery App (2.1M, 33%) drive three-quarters of revenue, with Takeaway (1.6M, 25%) as a steady third pillar.Seasonality: Revenue dips in mid-year (465K in June, 477K in August) and rebounds strongly into year-end (570K in October, 633K in December).Peak Hours & Days: Morning rush peaks at 9 AM (3.5K orders), with secondary evening demand at 7–8 PM (2.5K each). Friday (6.0K) and Saturday (5.4K) are the busiest days.Menu Heroes: Pastries (1,734.8K) and Hot Drinks (1,335.7K) dominate volume; top SKUs include Butter Croissant (325,465), Cappuccino (294,995), and Spanish Latte (283,600).🚀 Actionable Recommendations (What Drives Growth)Morning & Weekend Labor Alignment: Shift barista/baker coverage and prep batches toward 8–10 AM and Fridays/Saturdays to protect service speed and reduce wait-time drop-offs.High-Margin Breakfast & Coffee Combos: Bundle Butter Croissant or Zaatar Croissant (254,720) with Cappuccino / Spanish Latte to lift AOV above 187.22—especially during the Jun–Aug trough.VIP Retention & Occasional-to-Regular Conversion: VIPs generate 22.8% of revenue; pair loyalty perks for VIPs with targeted second-order offers for Occasional buyers.Branch Playbook for Underperformers: Audit assortment fit, delivery-app visibility, and local marketing at BF Gleem (238K) using BF Maadi / New Cairo as benchmarks.Delivery-App Margin Guardrails: Since Delivery App is 33% of revenue, track commission-adjusted contribution margin alongside gross sales.🛠️ SQL Modules BreakdownFileStageKey Highlights01_schema_and_load.sql🏗️ Schema & LoadCreates BakeryCafeDB, 6 relational tables, and BULK INSERT CSV ingestion.02_quality_indexes_and_stats.sql🛡️ Quality & TuningCovering indexes, STATISTICS IO/TIME, row counts, and reconciliation checks.03_analysis_queries.sql📈 Business Analysis34 deduplicated T-SQL queries (Q1–Q34) with English question headers.04_ab_testing_and_statistics.sql📊 Stats & A/B TestsIQR, STDEV, NTILE segmentation, and A/B tests (including 2023-01 sample scopes).05_powerbi_views.sql🎯 Reporting LayerCREATE OR ALTER VIEW objects for Power BI modeling (no SELECT *).
