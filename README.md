# Cyclistic Bike-Share Case Study

*Google Data Analytics Professional Certificate Capstone Project &middot; Tools: Excel (Power Query, Data Model, PivotTables, DAX measures) &middot; Data: 5.5 million rows from 2025*

## Summary

**Business question:** How do annual members and casual riders use Cyclistic bikes differently, and how can those differences guide a digital marketing campaign to convert casual riders into members?

**Key Findings:**
 - Casual riders took **36% of all 2025 rides** (2.0M of 5.5M), and their median ride length was **11.4 minutes vs. 8.6 for members**.
 - Casual rides peak on **weekends**, while member rides peak during **weekday rush hours**.
 - Almost 30% of all casual weekday rides also start during the **evening rush hour (4 to 7 PM)**.
 - Casual riding is much more seasonal: it rises **14 times from January to August**, compared with **4 times** for members.

**Recommendations:**
 1. Target commuting casual riders with advertising about how much they could save with an annual membership.
 2. Run the marketing campaign in spring, when casual riding is growing.
 3. Offer more membership options and exclusive badges for annual members to encourage casual riders to choose an annual membership.

## 1. Ask

**Scenario:** Cyclistic is a fictional bike-share company in Chicago that offers single-ride passes, full-day passes and annual memberships. Cyclistic's finance team has found that annual members are more profitable than casual riders, so Lily Moreno, the Director of Marketing, wants to convert casual riders into members.

**Business task:** Identify how annual members and casual riders use Cyclistic bikes differently, so the marketing team can design a digital campaign aimed at turning casual riders into members.

**Stakeholders:**
- Lily Moreno: Director of Marketing, responsible for the development of campaigns
- Cyclistic marketing analytics team: the team tasked with this analysis
- Cyclistic executive team: approves the final recommendations

## 2. Prepare

**Data source:** [Divvy trip data](https://divvy-tripdata.s3.amazonaws.com/index.html), January–December 2025 (12 CSV files), made available by Motivate International Inc. under this [license](https://divvybikes.com/data-license-agreement). Cyclistic is fictional, and the case study uses this real Chicago-based bike-share company's data in its place.

**Data structure:** One row per ride, with columns for ride ID, bike type, start and end time, start and end station names and IDs, start and end coordinates and rider type (member or casual).

**Data credibility (ROCCC):**

| Criterion | Assessment |
|---|:---|
| **Reliable** | Recorded automatically by the bike-share system; covers every ride |
| **Original** | First-party data published by Divvy |
| **Comprehensive** | Every ride for an entire calendar year, but no rider ID or pass type (see Limitations) |
| **Current** | 2025, the most recent complete year |
| **Cited** | Published publicly under a data license |

**Limitations:**
- **No rider IDs**. Rides can't be linked to individual people, so there is no way to distinguish between repeat riders and unique ones.
- **No pass-type data**. Both single-ride and full-day pass riders are classified as casual riders.
- **Station and coordinate columns were left out on purpose**. The business task focuses on *how* casual riders and members differ, not *where* they ride. Station fields were also frequently blank for electric bike rides, so a station analysis would have under-represented electric bike rides.

**Privacy:** The data contains no personally identifiable information. Rider names and payment details are not included.

## 3. Process

**Tools:** Excel with Power Query. The combined data has 5,552,994 rows, well over Excel's worksheet limit. I loaded all 12 files to Power Query (**Get Data → From Folder**), cleaned them and loaded the result to the Data Model (**Close & Load to → Only Create Connection → Add this data to the Data Model**).

**Cleaning Steps**

The full M code is in [power_query/cleaning_query.m](power_query/cleaning_query.m).

1. Converted all 12 monthly CSV files into .xlsx and stored them in one folder, then combined them with **From Folder**
2. Removed columns not needed for the analysis (`Source.Name`, `start_station_name`, `start_station_id`, `end_station_name`, `end_station_id`, `start_lat`, `start_lng`, `end_lat`, `end_lng`)
3. Checked for duplicate `ride_id` values (none found)
4. Kept only rides that started in 2025 (the January file included a few rides from December 2024)
5. Created `ride_length_mins` = `ended_at` − `started_at` (in minutes)
6. Removed rides with a length of ≤ 0 minutes (data errors)
7. Removed rides of 24 hours or more, which are most likely bikes that were lost or not docked properly
8. Added `day_of_week_num` (Sunday = 1), `day_of_week_name`, `month_num`, `month_name` and `hour`
9. Removed `started_at` and `ended_at` as they are no longer necessary
10. Capitalized the `member_casual` values (Casual/Member) for nicer visualizations

**Changelog**

A separate query ([power_query/cleaning_log.m](power_query/cleaning_log.m)) counts how many rows each step removed:

| Step | Rows Removed | % of Raw | Rows Remaining |
|---|---:|---:|---:|
| Raw data (12 combined files) | 0 | 0% | 5,552,994 |
| Duplicate `ride_id`s | 0 | 0% | 5,552,994 |
| Rides not starting in 2025 | 53 | <0.01% | 5,552,941 |
| Ride length ≤ 0 minutes | 29 | <0.01% | 5,552,912 |
| Ride length ≥ 24 hours | 5,585 | 0.10% | 5,547,327 |
| **Total removed** | **5,667** | **0.10%** | **5,547,327** |

**Final dataset:** 5,547,327 rows.

## 4. Analyze

- I built PivotTables from the Data Model and compared casual riders and members using several metrics, including hour, day, month and bike type.
- I created 3 DAX measures:

  ```dax
  Total Rides = COUNTROWS(Cyclistic_data_2025)
  Average Ride Length = AVERAGE(Cyclistic_data_2025[ride_length_mins])
  Median Ride Length = MEDIAN(Cyclistic_data_2025[ride_length_mins])
  ```

- I focused on the median ride length because a few very long casual rides were pulling the overall casual average up (average = 19.13 min vs. median = 11.38 min).

**Summary Statistics**

| Rider Type | Rides | Average Ride Length (min) | Median Ride Length (min) | % of Rides |
|---|---:|---:|---:|---:|
| Member | 3,552,553 | 11.95 | 8.58 | 64.04% |
| Casual | 1,994,774 | 19.13 | 11.38 | 35.96% |

**Key Findings:**

1. Casual riders took over a third of all rides during 2025 (2.0M), which indicates a large market of potential members.
2. Casual rides are 3 minutes longer. The median casual ride is 11.4 minutes, compared with 8.6 minutes for member rides.
3. Casual riders are most active on weekends, while members are most active on weekdays.
   - Members' busiest day is Thursday (575,857 rides). Their rides drop by about 23% per day on weekends.
   - Casual riders' busiest days are Saturday (413,144 rides) and Sunday (330,886 rides). Their rides drop by almost 33% per day on weekdays. On weekends, however, they nearly match members.
4. Members ride during rush hour. On weekdays, member rides peak at 8 AM (227,203) and 5 PM (322,169), indicative of commuting.
5. Some casual riders may also commute. Casual riders have a peak at 5 PM (137,159) on weekdays, and 29.5% of casual weekday rides start between 4 and 7 PM, similar to member rides (30.6%). However, only 4.2% of casual rides start at 8 AM, compared with 8.4% for members, which suggest that some of the evening casual rides are for leisure, not for commuting. Casual riders who do commute are an ideal group to convert to members.
6. On weekends, both groups have the same riding pattern. Rides build throughout the morning, then stay high from 12 PM to 4 PM, with a slight peak at 3 PM.
7. Casual rides are longest at midday. The median casual ride length rises to 13 minutes between 11 AM and 2 PM. Member median ride length stays steady throughout the day at 7–10 minutes.
8. Casual rides are much more seasonal.
   - Casual rides grow 14 times from January (24,076) to August (337,246), while member rides grow only 4 times from January (114,506) to August (452,355).
   - Growth takes off in spring. Casual rides triple from February (27,709) to March (85,662), while member rides grow 1.7 times in the same timeframe.
   - Both groups' ride length is similar during the winter months at about 7 minutes. Casual ride length, however, increases sharply from February (7.2 minutes) to March (10.2 minutes) and peaks in August (12.8 minutes), whereas member ride length is relatively steady throughout the year.
9. Bike type makes no difference. Both groups use classic and electric bikes in almost the same proportions.

| Rider Type | Classic Bike | Electric Bike |
|---|---:|---:|
| Member | 35.9% (1,274,447) | 64.1% (2,278,106) |
| Casual | 33.5% (667,976) | 66.5% (1,326,798) |

## 5. Share

All charts were built from PivotTables connected to the Data Model. Casual riders are shown in yellow and members in teal. The data behind each chart is in [summary data](summary_data/). The charts themselves can be found in [charts](charts/).

### Total rides

![Total rides](charts/total_rides_percent.png)

Casual riders took 2M rides in 2025. Without rider IDs, however, the number of individual riders behind those rides is unknown.

### Median ride length

![Median ride length](charts/median_ride_length.png)

The median casual ride is 33% longer than the median member ride. Medians are shown because a small number of very long casual rides pull the average up to 19.1 minutes.

### Rides by day of week

![Rides by day of week](charts/day_of_week.png)

Per day, casual riders take about 33% fewer rides on weekdays, while members take about 23% fewer on weekends.

### Weekday vs. weekend rides by hour

![Weekday rides by hour](charts/weekday_hour.png)

![Weekend rides by hour](charts/weekend_hour.png)

On weekdays, almost 30% of casual rides start between 4 and 7 PM, likely commutes. On weekends, both groups follow the same afternoon curve.

*Note: the weekday chart aggregates 5 days and the weekend chart 2 days, so their y-axes aren't directly comparable.*

### Median ride length by hour of the day

![Median ride length by hour](charts/median_ride_length_hour.png)

Before 9 AM, casual and member rides are almost the same length, which suggest some early casual rides may be commutes. From 10 AM to 3 PM casual rides are up to 5 minutes longer, which points to leisure riding.

### Rides by month

![Rides by month](charts/month.png)

Casual rides grow 14 times from January to August, member rides only 4 times.

### Median ride length by month

![Median ride length by month](charts/median_ride_length_month.png)

Casual ride length jumps in March (7.2 → 10.2 min), when leisure riding begins, while member ride length grows by only about 3 minutes from January to August. In winter, the two groups are almost the same.

## 6. Act

**Conclusion:** Members use Cyclistic as transportation: short rides at weekday rush hours, all year round. Casual riders mostly ride for leisure: longer rides on weekends and at midday, concentrated in summer. Some casual riders may also commute.

**Top three recommendations:**

1. **Target casual riders who commute**. Almost 30% of casual weekday rides start between 4 and 7 PM. Use in-app messaging, dock screens and social media to advertise how much money these riders can save with an annual membership. (Finding 5)
2. **Run a marketing campaign in spring**. Casual ride counts triple from February to March and continue to grow until they peak in August. A campaign starting in March and running through summer would reach prospective members while casual riding is growing. (Finding 8)
3. **Offer more membership options and annual member-exclusive badges**. Casual riders are most active on weekends and in summer, and their rides are longer and more leisure-focused. A weekend membership or a shorter 3- to 6-month plan could act as a stepping stone towards an annual membership. Adding annual member-exclusive tiered badges for different statistics (total rides and minutes ridden) could appeal to the more leisure-oriented casual riders and incentivize them to become members. (Findings 3 and 8)

Bike type isn't worth building the campaign around, since both groups use classic and electric bikes in almost the same proportions. (Finding 9)

**Next steps:**
- **Rider IDs:** measure how often individual casual riders ride, to find the frequent riders who would benefit most from an annual membership
- **Pricing data:** estimate how much revenue each recommendation could bring in

## Repository Contents

```
├── charts/
│   ├── day_of_week.png
│   ├── median_ride_length.png
│   ├── median_ride_length_hour.png
│   ├── median_ride_length_month.png
│   ├── month.png
│   ├── total_rides_percent.png
│   ├── weekday_hour.png
│   └── weekend_hour.png
├── power_query/
│   ├── cleaning_log.m            
│   └── cleaning_query.m          
├── summary_data/
│   ├── cyclistic_changelog.csv
│   ├── summary_by_day.csv
│   ├── summary_by_hour.csv
│   ├── summary_by_month.csv
│   ├── summary_median_by_hour.csv
│   └── summary_overview.csv
└── README.md
```

*The raw data files aren't included because of their size. They can be downloaded from the [Divvy trip data page](https://divvy-tripdata.s3.amazonaws.com/index.html).*
