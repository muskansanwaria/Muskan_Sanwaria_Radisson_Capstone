/* =====================================================================================================
   RADISSON HOTELS CAPSTONE  |  PROBLEM STATEMENT 2: CANCELLATIONS AND REVENUE LEAKAGE
   Author        : Muskan Sanwaria, Business Analyst
   Business owner: Director of Revenue Management
   Database      : MySQL 8.x  (window functions and CTEs are used)
   Tables used   : bookings, hotels, rooms, occupancy
   Period        : 1 April 2024 - 31 March 2026 (FY2024-25 and FY2025-26)

   HOW TO RUN    : Load the four CSVs, select your database, run Section 1, then run the file top to bottom.

   DATA-HANDLING RULES
   1. The analysis expects a CLEAN bookings table (Section 1 checks this).
   2. Financial year runs April to March and is taken from check_in_date.
   3. Realisation % = SUM(revenue_realized) / SUM(revenue_generated).
   4. Late cancellation = cancelled 2 days or fewer before check-in.
   5. OTAs = Booking.com, Agoda, Goibibo, MakeMyTrip, Expedia.
   6. The Result lines are the values expected on clean data. Confirm each against your own output.
   ===================================================================================================== */

-- =====================================================================================================
-- SECTION 1: DATA CHECKS
-- Goal: confirm the data can be trusted before reporting any KPI.
-- =====================================================================================================

-- ---- Check 1a: Rows, duplicates, dates and revenue --------------------------------------------------
-- Question : Are there duplicates, impossible dates or realised revenue above generated?
-- Logic    : Counts each problem in one pass.
-- Result   : Clean data: 935,148 rows and 0 for every problem. Raw data: 935,728 rows, 350 duplicates, 140
--            booked after check-in, 90 zero-night stays, 70 revenue errors.
-- Takeaway : If any problem count is above 0, clean the table before using the results below.

select count(*) as total_rows, count(*) - count(distinct booking_id) as duplicate_rows,
sum(booking_date > check_in_date) as booked_after_checkin, sum(checkout_date <= check_in_date) as zero_night_stays,
sum(revenue_realized > revenue_generated) as revenue_errors, sum(ratings_given not between 1 and 5) as invalid_ratings
from bookings;

-- ---- Check 1b: Platform spellings -------------------------------------------------------------------
-- Question : Is each platform spelled only one way?
-- Logic    : BINARY makes the grouping case-sensitive.
-- Result   : Clean data shows 9 platforms.
-- Takeaway : Variants such as MMT would be missed by the OTA rules.

select cast(p as char) as platform_exact, count(*) as bookings
from (select binary booking_platform as p from bookings) t
group by p order by p;

-- ---- Check 1c: Blank room capacity ------------------------------------------------------------------
-- Question : Is any capacity missing?
-- Logic    : Counts NULL capacity in occupancy.
-- Result   : Raw data has 30 blanks; clean data has 0.
-- Takeaway : Blanks would understate available room-nights in Query 9.

select sum(capacity is null) as blank_capacity from occupancy;

-- =====================================================================================================
-- SECTION 2: HEADLINE KPIs AND CANCELLATION DRIVERS
-- Goal: find how much is lost and what drives it.
-- =====================================================================================================

-- ---- Query 1: Yearly KPIs ---------------------------------------------------------------------------
-- Question : By financial year, what are bookings, cancellation rate, no-show rate, revenue and realisation
--            %?
-- Logic    : Financial year (April to March) is built from check_in_date. Rates are booking counts over all
--            bookings; realisation % is realised / generated revenue.
-- Result   : FY2024-25: 457,288 bookings, 21.08% cancelled, 3.69% no-show, 79.82% realisation. FY2025-26:
--            477,860, 22.60%, 3.53%, 78.51%.
-- Takeaway : Revenue generated grew about 11%, but cancellations rose 1.5 points and realisation fell 1.3
--            points.

select case when month(check_in_date)>=4 then concat ('FY',year(check_in_date),'-',right(year(check_in_date)+1,2))
else concat('FY',year(check_in_date)-1,'-',right(year(check_in_date),2)) 
end as financial_year,
count(booking_id) as total_bookings,
round((sum(case when booking_status = "cancelled" then 1 else 0 end) * 100) / count(booking_id),2) as cancellation_rate_pct,
round((sum(case when booking_status = "no show" then 1 else 0 end) * 100) / count(booking_id),2) as no_show_rate_pct,
sum(revenue_generated) as total_revenue_generated,
sum(revenue_realized) as total_revenue_realized,
round((sum(revenue_realized)*100) / sum(revenue_generated),2) as realisation_pct 
from bookings group by financial_year order by financial_year;

-- ---- Query 2: Cancellation rate by lead time --------------------------------------------------------
-- Question : Does a longer gap between booking and check-in mean more cancellations?
-- Logic    : DATEDIFF gives lead time; CASE groups it into buckets, ordered by the smallest lead time in
--            each.
-- Result   : 0-7 days together about 15.5%; 8-30 days 23.0%; 31-90 days 42.6%; beyond 90 days 70.7%.
-- Takeaway : The longer the lead time, the higher the risk. Long-lead bookings are the ones to secure with
--            a deposit.

select case when datediff(check_in_date,booking_date) = 0 then '0 days'
when datediff(check_in_date,booking_date) between 1 and 7 then '1-7 days'
when datediff(check_in_date,booking_date) between 8 and 30 then '8-30 days'
when datediff(check_in_date,booking_date) between 31 and 90 then '31-90 days'
else '90+ days' end as lead_time_bucket,
count(booking_id) as total_bookings,
sum(case when booking_status = 'cancelled' then 1 else 0 end) as cancelled_bookings,
round(sum(case when booking_status = 'cancelled' then 1 else 0 end)*100 / count(booking_id),2) as cancellation_rate_pct
from bookings group by lead_time_bucket order by min(datediff(check_in_date,booking_date));

-- ---- Query 3: Platform comparison -------------------------------------------------------------------
-- Question : Which platforms cancel and no-show most, and who accounts for the cancelled revenue?
-- Logic    : Rates are grouped by platform. SUM(...) OVER () gives total cancelled revenue, so each
--            platform's share can be calculated.
-- Result   : Cancellation: Booking.com 31.0%, Agoda 30.2%, MakeMyTrip 26.2%, Direct Online 21.3%, Corporate
--            10.4%, Direct Offline 7.2%. MakeMyTrip holds 24.3% of cancelled revenue.
-- Takeaway : The five OTAs make up about 66% of cancelled revenue. Direct Offline and Corporate are the
--            most reliable.

select booking_platform, round(sum(case when booking_status = 'cancelled' then 1 else 0 end)*100 / count(booking_id),2) as cancellation_rate_pct,
round((sum(case when booking_status = "no show" then 1 else 0 end) * 100) / count(booking_id),2) as no_show_rate_pct,
round((sum(case when booking_status = "cancelled" then revenue_generated end) * 100) /
 sum(sum(case when booking_status = "cancelled" then revenue_generated end)) over (),2) as share_of_cancelled_reveneue
from bookings group by booking_platform order by cancellation_rate_pct desc;

-- ---- Query 4a: When guests cancel -------------------------------------------------------------------
-- Question : How many days before check-in do guests cancel?
-- Logic    : Cancelled bookings only, bucketed by days from cancellation to check-in. A window total gives
--            each bucket's share.
-- Result   : Same day 18.7%, 1-2 days 36.3%, 3-7 days 16.4%, 8-30 days 19.5%, 31+ days 9.0%.
-- Takeaway : About 55% cancel within 2 days of arrival, when the room is very hard to resell.

select case when datediff(check_in_date,cancellation_date) = 0 then "0 (same day)"
            when datediff(check_in_date,cancellation_date) <= 2 then "1-2 days"
            when datediff(check_in_date,cancellation_date) <= 7 then "3-7 days"
            when datediff(check_in_date,cancellation_date) <= 30 then "8-30 days" else "31+ days" end as cancelled_how_early,
count(*) as cancellations, round((count(*)*100)/sum(count(*)) over(),2) as cancellation_pct
from bookings where booking_status = "cancelled" group by cancelled_how_early order by min(datediff(check_in_date,cancellation_date));
-- ---- Query 4b: Late cancellations and value recovered -----------------------------------------------
-- Question : By platform, what share cancels within 2 days, and how much value do charges recover?
-- Logic    : Late = 2 days or fewer before check-in. Recovered % = realised / generated revenue on
--            cancelled bookings.
-- Result   : Direct Offline 82.6% late, 45.8% recovered. Booking.com 61.0% late, 29.2% recovered. Corporate
--            0% recovered. Overall recovery is about 24%.
-- Takeaway : Most of the value of a cancelled booking is lost, even with the one-night charge.

select booking_platform, count(*) as total_cancellations,
round(sum(case when datediff(check_in_date,cancellation_date) <= 2 then 1 else 0 end)*100 / count(*),2) as pct_cancelled_within_2_days,
sum(revenue_generated) as total_cancelled_value,
sum(revenue_realized) as value_recovered,
round(sum(revenue_realized)*100 / sum(revenue_generated),2) as pct_value_recovered
from bookings where booking_status = "cancelled" and cancellation_date is not null
group by booking_platform order by total_cancellations desc;

-- ---- Query 5a: Monthly cancellation rate by property type -------------------------------------------
-- Question : Which property types and months cancel most?
-- Logic    : Join to hotels. CASE without ELSE returns NULL, which AVG() ignores, so each column averages
--            only its own hotels.
-- Result   : Leisure ranges from about 29% to 40%, peaking June to September. Business is about 17-19% and
--            Airport 15-18%.
-- Takeaway : Leisure hotels cancel about twice as often, especially in the monsoon.

select year(bookings.check_in_date) as yr,month(bookings.check_in_date) as mnth, round(100*avg(case when hotels.category = "business" then bookings.booking_status = "cancelled" end),2)
as business_pct,round(100*avg(case when hotels.category = "leisure" then bookings.booking_status = "cancelled" end),2) as leisure_pct,
round(100*avg(case when hotels.category = "airport" then bookings.booking_status = "cancelled" end),2) as airport_pct
from bookings join hotels using(property_id) group by yr,mnth order by yr,mnth;
-- ---- Query 5b: Stand-out dates at Leisure hotels ----------------------------------------------------
-- Question : Which check-in dates have the highest cancellation rates?
-- Logic    : Leisure bookings grouped by date; only dates with 300 or more bookings; top 15.
-- Result   : New Year dates lead (31 Dec 2025 48.4%, 30 Dec 2024 48.1%), followed by monsoon weekends.
-- Takeaway : Plan reconfirmations and resale ahead of New Year and monsoon weekends.

select bookings.check_in_date,count(*) as bookings, round(100*avg(bookings.booking_status = "cancelled"),1) as cancel_pct from bookings join hotels 
using(property_id) where category = 'leisure' group by 1 having count(*) >= 300 order by cancel_pct desc limit 15;

-- ---- Query 6a: Cancellation rate by number of guests ------------------------------------------------
-- Question : Do larger parties cancel more?
-- Logic    : Group by no_guests; zero-guest rows are excluded as invalid.
-- Result   : 1 guest 18.4%, 2 guests 23.1%, 3 guests 26.7%, 4 guests 38.4% (5 guests 36.9%, very few
--            bookings).
-- Takeaway : Risk rises with party size, so 4 or more guests earns a point in the risk score.

select no_guests,count(*) as bookings, round(avg(booking_status = "cancelled")*100,2) as cancellation_rate_pct from bookings where no_guests > 0
group by no_guests order by no_guests;
-- ---- Query 6b: Cancellation rate by room type -------------------------------------------------------
-- Question : Does room type change the cancellation rate?
-- Logic    : Join bookings to rooms and group by room class.
-- Result   : All four classes sit between about 21.4% and 21.9%.
-- Takeaway : Room type is not a driver, so it is left out of the risk score.

select rooms.room_class,count(*) as bookings, round(avg(booking_status = "cancelled")*100,2) as cancellation_rate_pct
from bookings join rooms on bookings.room_category = rooms.room_id
where no_guests > 0 group by 1 order by cancellation_rate_pct desc;

-- =====================================================================================================
-- SECTION 3: THE OCTOBER 2025 DIRECT ONLINE POLICY AND PRICING
-- Goal: test what the policy and the rate rises did.
-- =====================================================================================================

-- ---- Query 7a: Monthly trend by booking month -------------------------------------------------------
-- Question : How did the Direct Online cancellation rate move month by month against the OTAs?
-- Logic    : CTE groups April 2025 to March 2026 by booking month, because the rule depends on booking
--            date. LAG() gives the change in points.
-- Result   : Direct Online jumps from 17.9% (Sep 2025) to 33.9% (Oct 2025), about +16 points. OTAs stay
--            near 29%.
-- Takeaway : The jump starts in the month the policy began and does not appear for the OTAs.

with monthly as (select date_format(booking_date,'%Y-%m') as booking_month, case when booking_platform = "direct online" then "direct online" 
when booking_platform in ('booking.com','agoda','goibibo','makemytrip','expedia') then "OTA" else "others" end as grp,
count(*) as bookings, round(avg(booking_status = 'cancelled') *100,2) as cancel_rate_pct, 
round(sum(revenue_realized)*100/sum(revenue_generated),2) as realisation_pct from bookings where booking_date >='2025-04-01' and
booking_date < '2026-04-01' group by booking_month,grp)
select booking_month,grp,bookings,cancel_rate_pct,cancel_rate_pct - lag(cancel_rate_pct) over (partition by grp order by booking_month)
as mom_change_pts,realisation_pct from monthly having grp <> "others" order by grp,booking_month;
-- ---- Query 7b: Before and after, with OTAs as the comparison ----------------------------------------
-- Question : What changed in cancellation rate and realisation after 1 October 2025?
-- Logic    : Six booking months before vs six after. OTA terms did not change, so their movement stands for
--            seasonality.
-- Result   : Direct Online: cancellation 18.43% to 31.26%, realisation 80.85% to 71.23%. OTA: 28.44% to
--            26.52%, 75.47% to 76.58%.
-- Takeaway : Relative to OTAs, cancellations rose about 14.8 points and realisation fell about 10.7. Strong
--            evidence, not proof.

with cte as (select case when booking_platform = "direct online" then "direct online" 
when booking_platform in ('booking.com','agoda','goibibo','makemytrip','expedia') then "OTA" else "others" end as grp,
case when booking_date >= '2025-10-01' then 'after' else 'before' end as period,
round(avg(booking_status = 'cancelled') *100,2) as cancel_rate_pct, round(sum(revenue_realized)*100/sum(revenue_generated),2) as realisation_pct
from bookings where booking_date >= '2025-04-01' and booking_date < '2026-04-01' group by grp,period)
select grp, max(case when period = "before" then cancel_rate_pct end) as cancel_before,
            max(case when period = "after" then cancel_rate_pct end) as cancel_after,
            max(case when period = "after" then cancel_rate_pct end) - max(case when period = "before" then cancel_rate_pct end) as cancel_change_pts,
            max(case when period = "before" then realisation_pct end) as realisation_before,
            max(case when period = "after" then realisation_pct end) as realisation_after,
            max(case when period = "after" then realisation_pct end) - max(case when period = "before" then realisation_pct end) as realisation_change_pts
from cte group by grp having grp <> "others";

-- ---- Query 8: Rate rises vs cancellation change -----------------------------------------------------
-- Question : Did the hotels that raised rates most see cancellations rise most?
-- Logic    : ADR = checked-out revenue / nights. LAG() brings in the previous year's ADR and cancellation
--            rate; RANK() orders by ADR rise.
-- Result   : The top five raised ADR about 19-22% and their cancellation rate rose about 4.9-6.7 points;
--            most others rose under 2 points.
-- Takeaway : A strong association. Cause is not proven, since the new policy also falls in this year.

with cte as (select property_id,case when month(check_in_date)>=4 then concat ('FY',year(check_in_date),'-',right(year(check_in_date)+1,2))
else concat('FY',year(check_in_date)-1,'-',right(year(check_in_date),2)) end as fy,
round(sum(case when booking_status = "checked out" then revenue_realized end) / sum(case when booking_status = "checked out" then datediff(checkout_date,
check_in_date) end),2) as adr, round(100* avg(booking_status = 'cancelled'),2) as cancel_pct from bookings group by property_id, fy),
cte2 as (select property_id,fy,adr,cancel_pct, lag(adr) over (partition by property_id order by fy) as adr_prev,
lag(cancel_pct) over (partition by property_id order by fy) as cancel_prev from cte)
select hotels.property_name, hotels.category, round((cte2.adr/cte2.adr_prev-1) * 100,2) as adr_change_pct, cte2.cancel_pct - cte2.cancel_prev as cancel_change_pts,
rank() over (order by cte2.adr/cte2.adr_prev desc) as adr_rise_rank from cte2 join hotels using(property_id)
where cte2.fy = "fy2025-26" order by adr_rise_rank;

-- =====================================================================================================
-- SECTION 4: REVENUE AT RISK AND HOW TO PROTECT IT
-- Goal: rank the exposure and size the response.
-- =====================================================================================================

-- ---- Query 9: Revenue lost per available room-night -------------------------------------------------
-- Question : Which properties lose the most revenue for their size?
-- Logic    : Bookings and occupancy are totalled separately by property before joining, so rows do not
--            multiply.
-- Result   : Udaipur is highest (about Rs 4,757), then Goa Cavelossim (Rs 4,391). Leisure hotels fill the
--            top ten.
-- Takeaway : Start revenue protection at the Leisure hotels.

with rev as (select property_id, sum(revenue_generated - revenue_realized) as revenue_lost from bookings group by property_id),
cap as (select property_id, sum(capacity) as available_room_nights from occupancy group by property_id)
select rank() over (order by rev.revenue_lost / cap.available_room_nights desc) as risk_rank, hotels.property_name, hotels.category,
rev.revenue_lost,cap.available_room_nights, round(rev.revenue_lost / cap.available_room_nights,0) as lost_per_available_room_night 
from rev join cap using(property_id) join hotels using(property_id) order by risk_rank;

-- ---- Query 10: No-shows by platform and property type -----------------------------------------------
-- Question : Which combination has the worst no-show rate?
-- Logic    : Join to hotels, group by platform and category, sort highest first.
-- Result   : MakeMyTrip x Airport 7.77%, Goibibo x Airport 7.60%, Agoda x Airport 7.48%. Leisure is only
--            about 2-4%.
-- Takeaway : Target reminders and deposits at OTA bookings for airport hotels.

select bookings.booking_platform, hotels.category, count(*) as bookings, round(avg(bookings.booking_status = "no show")*100,2) as no_show_rate
from bookings join hotels using(property_id) group by 1,2 order by no_show_rate desc;

-- ---- Query 11a: Average share of bookings lost ------------------------------------------------------
-- Question : What share of booked rooms is lost to late cancellations and no-shows?
-- Logic    : Late cancellation = within 2 days of check-in. The suggested figure is no-show % + 55% of
--            late-cancel %; the 0.55 weight is an assumption.
-- Result   : Lost: Airport 17.2%, Business 13.5%, Leisure 18.5%. Formula gives about 12%, 9% and 12%.
-- Takeaway : These rest on averages and are too aggressive to apply directly. Use Query 11b to set the
--            level.

with ob as (select hotels.category, bookings.booking_id, case when bookings.booking_status = 'cancelled' and bookings.cancellation_date between 
date_sub(bookings.check_in_date,interval 2 day) and bookings.check_in_date then 1 else 0 end as late_cancellation,
case when bookings.booking_status = 'no show' then 1 else 0 end as no_show from bookings join hotels using(property_id)),
summary as (select category, count(*) as bookings, round(sum(late_cancellation)*100/count(*),2) as late_cancellation_pct, 
round(sum(no_show)*100/count(*),2) as no_show_pct from ob group by category order by category)
select *, round(late_cancellation_pct + no_show_pct,2) as total_lost_pct, round(no_show_pct + (0.55*late_cancellation_pct),0) as safe_overbooking_pct
from summary order by total_lost_pct desc;

-- ---- Query 11b: Night-by-night spread, to set a safe overbooking level ------------------------------
-- Question : How low does the lost share go on a poor night?
-- Logic    : Lost share per property and check-in date, then PERCENT_RANK() finds the 5th percentile and
--            median for each property type.
-- Result   : 5th percentile: Airport 12.1%, Business 5.8%, Leisure 6.5%.
-- Takeaway : Start at about half the 5th percentile: Airport 6%, Business 3%, Leisure 3%, only on nearly
--            full nights.

with nights as (
select h.category, sum((b.booking_status = 'cancelled' and datediff(b.check_in_date, b.cancellation_date) between 0 and 2)
or b.booking_status = 'no show') / count(*) as lost_share
from bookings b join hotels h using(property_id) group by b.property_id, h.category, b.check_in_date),
ranked as (select category, lost_share, percent_rank() over (partition by category order by lost_share) as pr from nights)
select category, round(100*min(case when pr >= 0.05 then lost_share end),1) as p5_pct,
round(100*min(case when pr >= 0.50 then lost_share end),1) as median_pct
from ranked group by category;

-- =====================================================================================================
-- SECTION 5: CANCELLATION RISK SCORE
-- Goal: score each booking using only what is known when it is made.
-- =====================================================================================================

-- ---- Query 12a: Risk score view ---------------------------------------------------------------------
-- Question : How risky is each booking?
-- Logic    : Lead time 91+ days +3, 31-90 +2, 8-30 +1; OTA +2; Direct Online +1; Leisure +1; June-September
--            stay +1; 4+ guests +1. actual_status is kept only for validation.
-- Result   : Creates a view with one row and one score per booking.
-- Takeaway : No field known only after the outcome is used in the score.

create or replace view cancellation_risk as
select b.booking_id, b.property_id, h.property_name, h.category, b.check_in_date, b.booking_date, b.booking_platform,
datediff(b.check_in_date, b.booking_date) as lead_days, b.no_guests, b.revenue_generated,
(case when datediff(b.check_in_date, b.booking_date) > 90 then 3 when datediff(b.check_in_date, b.booking_date) > 30 then 2
when datediff(b.check_in_date, b.booking_date) > 7 then 1 else 0 end) +
(case when b.booking_platform in ('booking.com','agoda','goibibo','makemytrip','expedia') then 2 when b.booking_platform = 'direct online' then 1
else 0 end) +
(case when h.category = 'leisure' then 1 else 0 end) +
(case when month(b.check_in_date) in (6,7,8,9) then 1 else 0 end) +
(case when b.no_guests >= 4 then 1 else 0 end) as risk_score, b.booking_status as actual_status from bookings b join hotels h using(property_id);

-- ---- Query 12b: Risk bands --------------------------------------------------------------------------
-- Question : How are scores grouped?
-- Logic    : High = 6 or more, Medium = 3 to 5, Low = 0 to 2.
-- Result   : Creates a view that adds risk_band to every booking.
-- Takeaway : Three bands are easy for hotel teams to act on.

create or replace view cancellation_risk_banded as select cancellation_risk.*, case when risk_score >= 6 then 'High' when risk_score >= 3 then 'Medium'
 else 'Low' end as risk_band from cancellation_risk;
 
-- ---- Query 12c: Validate the score ------------------------------------------------------------------
-- Question : Does the High band really cancel more?
-- Logic    : Actual cancellation rate per band.
-- Result   : Low 14.88% (520,349 bookings), Medium 28.40% (382,888), High 57.07% (31,911).
-- Takeaway : High cancels about 3.8 times as often as Low. Weights were set on this data, so test on new
--            bookings too.

select risk_band, count(*) as bookings, round(100*avg(actual_status='cancelled'),2) as cancellation_rate_pct from cancellation_risk_banded
group by risk_band order by field(risk_band,'Low','Medium','High');

-- ---- Query 12d: Stored procedure sp_cancellation_risk -----------------------------------------------
-- Question : Which bookings should one hotel follow up for a date range?
-- Logic    : Inputs: property id, start date, end date, number of rows. Sorted by score, then booking
--            value.
-- Result   : Creates a reusable procedure.
-- Takeaway : A General Manager can pull a short call list in one line.

drop procedure if exists sp_cancellation_risk;
delimiter //
create procedure sp_cancellation_risk (in p_property_id int, in p_from date, in p_to date, in p_top int)
begin select booking_id , property_name, check_in_date, booking_platform, lead_days, no_guests, revenue_generated as value_at_risk, risk_score,
risk_band from cancellation_risk_banded where property_id = p_property_id and check_in_date between p_from and p_to
order by risk_score desc, revenue_generated desc limit p_top;
end //
delimiter ;

-- ---- Query 12e: Example call ------------------------------------------------------------------------
-- Question : What are the top 10 risk bookings for property 19189 in July 2025?
-- Logic    : Calls the procedure.
-- Result   : Ten High-band bookings for Goa Candolim.
-- Takeaway : Reconfirm these first and consider asking for a deposit.

call sp_cancellation_risk(19189,'2025-07-01','2025-07-31',10);
