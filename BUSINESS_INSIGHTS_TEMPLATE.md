# Business Insights & Recommendations (fill after running the SQL)

Use the query results from `sql/03_analysis_queries.sql`. Do not invent findings—record the actual values you see in MySQL.

## Findings
1. **Monthly revenue trend:** [Month/value and what changed]
2. **Top category:** [Category, item revenue, share if calculated]
3. **Top products:** [Product names and revenue]
4. **Customer behaviour:** [Repeat-customer count or top customer pattern]
5. **Order outcomes:** [Cancellation and return percentages]
6. **Payment outcomes:** [Method/status pattern]
7. **Geographic pattern:** [Top state by delivered revenue]
8. **Data quality:** [Whether the order-total reconciliation query returned any rows]

## Recommendations
- Investigate the highest-revenue categories and ensure adequate inventory.
- Review cancellation and return reasons before proposing operational changes.
- Encourage repeat purchases with targeted campaigns, after validating customer segments.
- Monitor monthly revenue and average order value together; one metric alone may hide changes in order volume.
- Track profit separately once cost-of-goods and operating-cost data are available.

## Limitations
- Synthetic data only; no conclusions should be presented as real-market findings.
- No cost or margin fields are available.
- The dataset covers a limited date range and is designed for SQL practice.
