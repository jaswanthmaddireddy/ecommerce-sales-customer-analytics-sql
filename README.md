# E-commerce Sales & Customer Analytics using SQL

A portfolio-ready SQL analytics project built with **MySQL 8.0+**. It models a fictional e-commerce business and answers practical questions about revenue, products, customers, payments, and order outcomes.

> **Data note:** All customers, orders, and transactions in this repository are synthetic and created for learning/demo purposes. They are not real customer data. Business metrics are only valid for this sample dataset.

## Business questions answered
- How do order statuses break down?
- What is monthly delivered-order revenue and average order value?
- Which product categories and products contribute the most item revenue?
- Which customers have the highest delivered order value?
- Which customers place repeat orders?
- How do payment methods compare by payment status?
- What are cancellation and return rates?
- Which states generate the most delivered-order revenue?
- How do products rank within each category?
- How does monthly revenue change versus the prior month?
- Which customers have no delivered orders?
- Do stored order totals reconcile with item totals and shipping?

## Tech stack
- MySQL 8.0+
- SQL: DDL/DML, constraints, joins, aggregations, subqueries, CTEs, window functions, views, indexes
- Git/GitHub for version control

## Repository structure
```text
ecommerce-sales-customer-analytics-sql/
├── README.md
├── BUSINESS_INSIGHTS_TEMPLATE.md
├── .gitignore
└── sql/
    ├── 01_schema.sql
    ├── 02_seed_data.sql
    └── 03_analysis_queries.sql
```

## Database design
- `customers`: customer profile and signup date
- `products`: catalog, category, unit price, brand, stock quantity
- `orders`: one row per order, customer, status, date and order total
- `order_items`: products and quantities within each order, with discounts
- `payments`: one payment record per order, method and payment status

Relationships:
- One customer can have many orders.
- One order can have many order items.
- One product can appear in many order items.
- Each order has one payment record in this sample model.

## How to run in MySQL Workbench
1. Install/open MySQL Server and MySQL Workbench.
2. Open `sql/01_schema.sql` and execute it. This creates `ecommerce_analytics` and its tables.
3. Open `sql/02_seed_data.sql` and execute it to insert the synthetic sample dataset.
4. Open `sql/03_analysis_queries.sql`.
5. Run the queries individually or select a query block and execute it.
6. Start with the row-count sanity check and review the results before interpreting metrics.

**Important:** `01_schema.sql` drops and recreates the project tables. Do not run it against a database containing data you need to keep.

## Notes on metric definitions
- Revenue queries use **delivered orders** unless a query explicitly says otherwise.
- `order_total` includes item discounts and shipping as stored in the sample order record.
- Product/category revenue is item revenue after item discounts and excludes shipping.
- Customer lifetime order value is a revenue proxy, **not profit**.
- This project does not calculate margin because product cost data is not included.
- The seed data is synthetic and the data generator creates a compact learning dataset, not a statistically representative market sample.

## Skills demonstrated
- Relational schema design and referential integrity
- Data exploration and quality checks
- Multi-table joins and conditional aggregation
- Business KPI calculations
- CTEs and window functions (`DENSE_RANK`, `LAG`)
- Reusable views and indexes
- Translating business questions into SQL queries

## Suggested GitHub description
`MySQL analytics project exploring e-commerce revenue, customer behaviour, product performance, payment outcomes, and order trends using joins, CTEs, window functions, and business KPIs.`

## Resume bullet (use after you have run and reviewed the project)
**E-commerce Sales & Customer Analytics | MySQL**
- Designed a relational e-commerce database with five connected tables, primary/foreign-key constraints, and indexes.
- Wrote SQL analyses using joins, aggregations, CTEs, and window functions to evaluate monthly revenue, product/category performance, repeat customers, payment outcomes, and order trends.
- Added data-quality checks and a reusable view to support consistent reporting on a synthetic dataset.

Only include tools and tasks you have personally run and can explain in an interview.
