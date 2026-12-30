
# NOVA Procurement Intelligence 360°

### End-to-End Procurement Analytics | Automotive Industry

An end-to-end Business Intelligence project designed to analyze procurement operations, supplier performance, spending, budget control, CAPEX investments, and data quality.

> **Project type:** Independent portfolio project  
> **Industry:** Automotive | Tier 1  
> **Data:** Synthetic data created for demonstration and analytical purposes.

---

## Project Overview

NOVA Procurement Intelligence 360° integrates procurement and financial information into a centralized analytical solution.

The project follows the procurement lifecycle, from Purchase Requisitions (PR) and Request for Quotations (RFQ) to Purchase Orders (PO), Goods Receipts, Invoices, and Payments.

The solution combines relational database design, SQL analysis, data transformation, data modeling, and interactive dashboards to support procurement visibility and data-driven decision-making.

## Business Scope

The project covers five analytical areas:

1. **Executive Overview** – Overall procurement performance and spending visibility.
2. **Supplier Performance** – Supplier participation, quotation activity, lead time, and quality impact.
3. **Budget & Financial Control** – Budget allocation, spending trends, and financial monitoring.
4. **CAPEX & Investment Analysis** – Capital investment requests and project status.
5. **Procurement Operations & Data Quality** – Transaction volumes and data validation controls.

## Technology Stack

| Technology | Application |
|---|---|
| MySQL | Relational database design and data storage |
| SQL | Data analysis, validation, and business queries |
| Power Query | Data cleaning and transformation |
| Power BI | Interactive dashboards and data visualization |
| DAX | KPI calculations and analytical measures |

## Data Model

The synthetic dataset includes:

- 3,198 master data records across 16 datasets.
- 19,239 transactional records across 11 datasets.
- 300 suppliers.
- 420 materials.
- 12 buyers.
- 25 cost centers.
- 4 operational sites.
- 1,463 purchase orders.
- 2,037 goods receipt records.
- 1,319 invoices.
- 1,152 payments.

## Key Analytical Findings

- Direct Procurement represents 72.33% of the analyzed financial classification.
- The two manufacturing plants account for approximately 76.3% of analyzed spend.
- Supplier–Material assignment coverage reaches 98.33%.
- Average goods receipt lead time is 32.30 days.
- The 2027 simulated annual budget totals MXN $100.9 million.
- The CAPEX portfolio includes 12 projects with MXN $48.45 million in requested investment.
- A quotation comparison identified MXN $177.12 million in theoretical potential savings, not realized savings.

**Data quality note:** Certain purchase order and invoice amount reconciliations remain provisional and are documented in the project findings.

## Data Quality & Controls

The project includes validation checks for:

- Missing supplier tax identification data.
- Supplier–Material assignment gaps.
- Purchase requisition date inconsistencies.
- Purchase order line amount variances.
- Goods receipt quantity inconsistencies.
- Invoice amount reconciliation differences.
- Missing contract supplier and date information.

## Project Deliverables

- Relational MySQL database.
- SQL scripts for schema creation, master data, and operational transactions.
- SQL analytical queries.
- Power BI dashboard with five analytical pages.
- [View Power BI Dashboard (PDF)](03_PowerBI/NOVA_Procurement_Intelligence_360_Dashboard.pdf)
- Executive report documenting methodology, findings, limitations, and recommendations.

## Technical Resources

Additional technical resources are maintained in a private repository and are available upon request for technical review.

The private repository includes:
- **Power BI:** Editable `.pbix` report.
- **MySQL:** Complete database backup (`.sql`).

These resources provide additional technical insight into the project's data model, database structure, and business intelligence implementation.

## Important Disclaimer

NOVA AUTOMOTIVE SYSTEMS is a fictional company created for this independent portfolio project. All records, suppliers, transactions, budgets, and analytical results are synthetic and do not represent actual company operations.

---

**Project focus:** Procurement Analytics | Business Intelligence | Data Quality | Financial Analysis
