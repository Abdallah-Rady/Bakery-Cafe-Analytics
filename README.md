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
