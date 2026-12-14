# Sales Pipeline & Revenue Forecasting Dashboard (Power BI & PostgreSQL)

## Project Overview
An end-to-end B2B sales pipeline and revenue forecasting solution built using **PostgreSQL**, **Microsoft Excel (Power Query)**, and **Power BI Desktop**. The dashboard tracks deal progression across funnel stages, identifies bottlenecks, and projects weighted monthly revenue.

- **Live Portfolio & Dashboard Visuals:** [View on Notion](https://naimul-alam.notion.site/Naimul-Alam-Data-Analytics-Portfolio-41cd70580cf380b49802ffe30b506e74)

## Tools & Skills Applied
- **PostgreSQL (pgAdmin):** Data cleaning, multi-table `JOIN`s, `GROUP BY` aggregations, `CASE` segmentation, and analytical `VIEW`s.
- **Excel & Power Query:** Deduplication, date standardization, and missing-value handling.
- **Power BI Desktop:** Star-schema data modeling, interactive slicers, KPI cards, and custom **DAX** measures.

## Key DAX Measures Used
- `Total Pipeline Value = SUM(Fact_Deals[Deal_Amount])`
- `Weighted Forecast = SUMX(Fact_Deals, Fact_Deals[Deal_Amount] * Fact_Deals[Win_Probability])`
- `Win Rate % = DIVIDE(CALCULATE(COUNTROWS(Fact_Deals), Fact_Deals[Stage] = "Closed Won"), COUNTROWS(Fact_Deals), 0)`
- `Avg Sales Cycle (Days) = AVERAGEX(FILTER(Fact_Deals, Fact_Deals[Stage] = "Closed Won"), DATEDIFF(Fact_Deals[Created_Date], Fact_Deals[Close_Date], DAY))`

## Key Business Insights
- **Stage Bottleneck:** Majority of deal drop-offs occurred between *Proposal Sent* and *Negotiation*, highlighting a need for structured follow-up cadences.
- **Revenue Concentration:** Top 3 industry verticals contributed over 60% of closed-won revenue with shorter average sales cycles.
