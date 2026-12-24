<div align="center">

# ☕ Bakery & Cafe Analytics
### End-to-End Business Intelligence, SQL Analytics & Statistical Modeling

[![SQL Server](https://img.shields.io/badge/SQL_Server-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](sql/)
[![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)](AbdallahRady.pbix)
[![Status](https://img.shields.io/badge/Status-Completed-2EA44F?style=for-the-badge)](#)
[![Author](https://img.shields.io/badge/Author-Abdallah_Rady-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/abdallah-rady-747755436/)

**Transforming raw multi-branch bakery & cafe transactions into executive KPIs, customer segmentation, A/B testing insights, and interactive Power BI storytelling.**

[Explore SQL Scripts](sql/) • [Dashboard Preview](#-dashboard-preview) • [Project Architecture](#-project-architecture) • [Connect with Me](#-author)

</div>

---

## 📌 Project Overview

This project delivers a complete **end-to-end analytics pipeline** for a multi-branch Bakery & Cafe chain (`BakeryCafeDB`). Designed with an executive mindset, it connects raw CSV ingestion and relational modeling directly to **34 deduplicated business queries**, **statistical dispersion & A/B testing**, and a **multi-page Power BI dashboard**.

> **Core Focus:** Revenue optimization, branch performance benchmarking, customer retention & segmentation, menu profitability, and peak-hour staffing readiness.

---

## 🏗️ Project Architecture

```text
  [ Raw CSV Extracts ]
           │
           ▼  (01_schema_and_load.sql)
  [ SQL Server: BakeryCafeDB ] ─── 6 Normalized Tables (branches, customers, products, employees, orders, order_items)
           │
           ▼  (02_quality_indexes_and_stats.sql)
  [ Data Quality & Performance ] ── Row Counts, Reconciliation, Covering Indexes & IO/TIME Stats
           │
           ├──► (03_analysis_queries.sql) ────────► 34 Deduplicated Business Queries (Q1–Q34)
           ├──► (04_ab_testing_and_statistics.sql) ► IQR, STDEV, NTILE Segmentation & A/B Tests
           │
           ▼  (05_powerbi_views.sql)
  [ Semantic Reporting Views ] ──── Clean Views (sales_detail, vw_monthly_kpis, vw_customer_360, vw_branch_performance)
           │
           ▼
  [ Power BI Interactive Dashboard ] ─── Executive Overview • Customer Insights • Menu & Timing
