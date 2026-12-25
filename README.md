# Radisson Hotels India | Revenue Performance & Business Analytics Capstone

**A Business Analytics Capstone Project by Muskan Sanwaria**

[![Excel](https://img.shields.io/badge/Excel-Data%20Analysis-green)](https://www.microsoft.com/excel)
[![MySQL](https://img.shields.io/badge/MySQL-SQL%20Analysis-blue)](https://www.mysql.com/)
[![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)](https://powerbi.microsoft.com/)

---

## 1. Project Overview

This project focuses on analysing hotel revenue performance, occupancy patterns, booking cancellations and revenue leakage across 24 Radisson hotel properties in India.

The objective is to identify operational inefficiencies, understand revenue performance drivers and develop data-driven business recommendations to improve hotel profitability and capacity utilisation.

The project simulates the role of a Business Analyst working with Revenue Management and Operations teams.

**Note:** This is an independent academic capstone project based on simulated data. It is not an official Radisson Hotel Group project or document.

## 2. Business Problem

Despite operating across multiple hotel categories, the business faces challenges related to:

- Underutilised room capacity.
- Booking cancellations and potential revenue leakage.
- Differences in occupancy and pricing performance.
- Opportunities to improve revenue realisation.

The analysis addresses three major business questions:

| Business Area | Key Business Question | Tool |
|---|---|---|
| Occupancy & Capacity | Where are rooms going unsold, and which gaps should be closed first? | Excel |
| Cancellations & Revenue Leakage | What drives cancellations, and how can realised revenue be protected? | MySQL |
| Pricing & Revenue Performance | Where are room rates and occupancy moving against each other? | Power BI |

## 3. Project Scope & Dataset

- **Properties:** 24 hotels across India.
- **Hotel Categories:** Business, Leisure and Airport.
- **Analysis Period:** April 2024 – March 2026.
- **Data Tables:** Bookings, Occupancy, Hotels and Rooms.
- **Data Source:** Simulated hotel operations dataset.

The raw CSV datasets are not included in this repository.

### Data Preparation

Data cleaning and preparation included:

- Removing duplicate and invalid bookings.
- Correcting realised revenue errors.
- Standardising platform and city names.
- Handling invalid ratings.
- Filling missing room capacity values.

Booking records were reduced from 935,728 to 935,148 after cleaning. Further details are documented in the Data Quality Log.

## 4. Tools & Technical Skills

| Tool | Application |
|---|---|
| Microsoft Excel | Data cleaning, Power Query, Power Pivot, PivotTables and occupancy analysis |
| MySQL | Data querying, aggregations, CTEs, window functions and cancellation analysis |
| Power BI | Data modelling, DAX measures, KPI analysis and interactive dashboards |

## 5. Analysis & Key Findings

### A. Occupancy & Capacity Analysis – Excel

**Objective:** Identify underutilised room capacity and understand occupancy performance across properties.

Key findings:

- Overall occupancy was 69.2%, against a 75% target.
- The occupancy gap represented approximately 100,365 room-nights over two years.
- Business hotels recorded 75.7% weekday occupancy compared with 62.5% on weekends.

### B. Cancellations & Revenue Leakage – MySQL

**Objective:** Understand cancellation patterns, booking behaviour and revenue realisation.

Key findings:

- 21.9% of bookings were cancelled.
- 55% of cancellations occurred within two days of check-in.
- Following the October 2025 policy change, Direct Online cancellation rates increased from 18.4% to 31.3%.
- Direct Online revenue realisation declined from 80.9% to 71.2%, while OTAs did not show the same movement.

### C. Pricing & Revenue Performance – Power BI

**Objective:** Evaluate the relationship between room pricing, occupancy and revenue performance.

Key findings:

- In FY 2026, ADR increased by 5.9%.
- Occupancy declined by 1.8 percentage points.
- RevPAR grew by only 3.6%.

This highlights the importance of evaluating pricing decisions alongside occupancy rather than relying on room rates alone.

## 6. Business Recommendations

Based on the analysis, the following recommendations were developed:

1. **Cancellation Management:** Introduce Flex and Saver rate plans instead of offering free cancellation up to one day before arrival.
2. **Pricing Optimisation:** Review steep rate increases at five hotels, initially testing at Udaipur and Jaipur.
3. **Weekend Occupancy:** Introduce targeted weekend packages for Business hotels.
4. **Seasonal Demand:** Develop monsoon-focused promotional programmes for Leisure hotels.
5. **Revenue Protection:** Identify high-risk bookings for follow-up and pilot controlled overbooking.

*Value estimates are scenarios rather than forecasts, and individual recommendations may overlap.*

## 7. Repository Structure

```text
Muskan_Sanwaria_Radisson_Capstone/
│
├── 1_Framing_Notes/
│   └── Project framing and recommendations
│
├── 2_Excel/
│   └── Excel workbook, Power Query scripts
│       and Data Quality Log
│
├── 3_SQL/
│   └── MySQL queries and analysis outputs
│
├── 4_PowerBI/
│   └── Power BI dashboard, DAX measures,
│       theme and supporting files
│
├── 5_Executive_Deck/
│   └── Executive presentation
│
└── README.md
```

## 8. How to Explore the Project

**Excel Analysis**
- Open the Excel workbook in Excel for Windows with Power Pivot.
- Update the source folder path in Power Query.
- Select Data → Refresh All.

**SQL Analysis**
- Load the four required tables into MySQL 8.
- Apply the documented cleaning rules.
- Execute `Radisson.sql` to explore the analysis.

**Power BI Dashboard**
- Open the `.pbix` file using Power BI Desktop.
- Update the data source path.
- Refresh the dataset to explore the dashboard.

The raw CSV files are not included, so the analysis files may require an appropriately structured replacement dataset to refresh.

## 9. KPI Definitions

| KPI | Definition |
|---|---|
| Occupancy % | Rooms Sold / Rooms Available |
| ADR | Checked-out Revenue / Room-nights Sold |
| RevPAR | Realised Revenue / Rooms Available |
| Revenue Realisation % | Realised Revenue / Generated Revenue |

**Additional conventions:**
- Financial year: April to March.
- Weekend nights: Friday and Saturday.

## 10. Project Limitations

- The dataset is simulated and does not represent actual Radisson operational records.
- Commission costs, competitor rates and guests' reasons for cancellation are unavailable.
- Relationships between rate changes, policies and cancellations indicate patterns, not proven causation.
- Risk-score weights were developed and tested on the same dataset.
- Dashboard year-on-year values are meaningful only when a single financial year (2026) is selected.

## 11. Key Learning Outcomes

Through this capstone project, I applied business analysis and data analytics techniques to a simulated hospitality business scenario, including:

- Translating business problems into analytical questions.
- Analysing operational and revenue performance.
- Writing SQL queries to identify cancellation patterns.
- Building analytical dashboards and KPI measures.
- Converting data findings into actionable business recommendations.

---

**Created by: Muskan Sanwaria**  
Business Analyst | Economics Postgraduate | Data Analytics

[GitHub Repository](https://github.com/muskansanwaria/Muskan_Sanwaria_Radisson_Capstone)
