# Radisson Hotels India: Revenue Performance Capstone

**Muskan Sanwaria, Business Analyst**
[LinkedIn](https://www.linkedin.com/in/muskan-sanwaria-a4ab5a413)

An academic project on simulated data. It is not an official Radisson document.

## Business questions

| # | Problem | Question | Tool |
|---|---|---|---|
| 1 | Occupancy | Where are rooms going unsold, and which gaps should be closed first? | Excel |
| 2 | Cancellations | What drives cancellations, and how can realised revenue be protected? | MySQL |
| 3 | Pricing | Where are room rate and occupancy moving against each other? | Power BI |

## Data

24 hotels (Business, Leisure and Airport), April 2024 to March 2026, in four files: `bookings`, `occupancy`, `hotels` and `rooms`. The raw CSVs are not included in this repository.

Cleaning removed duplicate and invalid bookings (935,728 to 935,148 rows), corrected realised revenue errors, standardised platform and city names, blanked invalid ratings and filled missing room capacity. Details are in the Data Quality Log.

## Key findings

- **Occupancy** is 69.2% against a 75% target, a gap of 100,365 room-nights over two years. Business hotels fall from 75.7% on weekdays to 62.5% on weekends.
- **Cancellations:** 21.9% of bookings cancel, and 55% of cancellations come within 2 days of check-in.
- **October 2025 policy:** Direct Online cancellations rose from 18.4% to 31.3% and realisation fell from 80.9% to 71.2%, while OTAs did not move the same way.
- **Pricing:** in FY 2026, ADR rose 5.9% but occupancy fell 1.8 points, so RevPAR grew only 3.6%.

## Recommendations

1. Offer Flex and Saver rates in place of free cancellation up to 1 day before arrival.
2. Trim the steep rate rises at five hotels, testing first at Udaipur and Jaipur.
3. Introduce weekend packages at Business hotels.
4. Run a monsoon programme at Leisure hotels.
5. Call high-risk bookings and pilot controlled overbooking.

Value estimates are scenarios, not forecasts, and overlap with one another.

## Folder structure

```
01_framing_notes/   three framing notes and the recommendations (PDF)
02_excel/           workbook, Power Query scripts, data quality log
03_sql/             Radisson.sql and output slides
04_powerbi/         .pbix file, theme, DAX measures, annotated deck
05_executive_deck/  executive summary deck
README.md
```

## How to run

- **Excel:** open the workbook in Excel for Windows with Power Pivot. In Power Query, change the source folder path to where your CSVs are, then select **Data > Refresh All**.
- **SQL:** load the four tables into MySQL 8 and apply the cleaning rules above. Then run `Radisson.sql`; its first section checks that the data is clean.
- **Power BI:** open the `.pbix`, update the data source path and refresh.

## Definitions

- The financial year runs April to March.
- Weekend nights are Friday and Saturday.
- Occupancy = rooms sold / rooms available.
- ADR = checked-out revenue / room-nights sold.
- RevPAR = realised revenue / rooms available.
- Realisation = realised revenue / generated revenue.

## Limitations

- The data is simulated.
- Commission costs, competitor rates and guests' reasons for cancelling are not available.
- The links between rate rises, policy and cancellations are strong patterns, not proof of cause.
- Risk-score weights were set and tested on the same data.
- Dashboard year-on-year values are meaningful only when a single financial year (2026) is selected.
