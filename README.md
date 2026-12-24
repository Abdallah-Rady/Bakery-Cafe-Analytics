# Bakery & Cafe Analytics — SQL Server & Power BI

End-to-end data analytics project for a multi-branch bakery and cafe operation (`BakeryCafeDB`), covering relational schema design, data quality and reconciliation checks, 34 deduplicated business queries (`Q1`–`Q34`), statistical dispersion and A/B testing, reporting views, and an interactive Power BI dashboard.

## Repository Structure

```text
Bakery-Cafe-Analytics/
├── README.md
├── AbdallahRady.pbix                      # Power BI report (move to powerbi/ if reorganizing)
├── BakeryCafe/                            # Dashboard screenshots (move to assets/ if reorganizing)
│   ├── cover.png
│   ├── page1_overview.png
│   ├── page2_customers.png
│   └── page3_menu_timing.png
└── sql/
    ├── 01_schema_and_load.sql             # Database creation, 6 core tables, BULK INSERT
    ├── 02_quality_indexes_and_stats.sql   # Reconciliation, indexes, IO/TIME stats, row counts
    ├── 03_analysis_queries.sql            # Deduplicated business queries (Q1-Q34)
    ├── 04_ab_testing_and_statistics.sql   # Dispersion (NTILE, IQR, STDEV) & A/B tests
    └── 05_powerbi_views.sql               # Final reporting views for Power BI
