CREATE OR REPLACE TRANSIENT TABLE cricket.consumption.date_rnage01 (
    date DATE
);

INSERT INTO cricket.consumption.date_rnage01 (date)
SELECT DATEADD(
           DAY,
           ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1,
           '2000-01-01'::DATE
       )
FROM TABLE(GENERATOR(ROWCOUNT => 8766));

INSERT INTO cricket.consumption.date_dim (
    Date_ID,
    Full_Dt,
    Day,
    Month,
    Year,
    Quarter,
    DayOfWeek,
    DayOfMonth,
    DayOfYear,
    DayOfWeekName,
    IsWeekend
)
SELECT
    ROW_NUMBER() OVER (ORDER BY Date) AS DateID,
    Date AS FullDate,
    EXTRACT(DAY FROM Date) AS Day,
    EXTRACT(MONTH FROM Date) AS Month,
    EXTRACT(YEAR FROM Date) AS Year,
    CASE
        WHEN EXTRACT(QUARTER FROM Date) IN (1, 2, 3, 4)
        THEN EXTRACT(QUARTER FROM Date)
    END AS Quarter,
    DAYOFWEEKISO(Date) AS DayOfWeek,
    EXTRACT(DAY FROM Date) AS DayOfMonth,
    DAYOFYEAR(Date) AS DayOfYear,
    DAYNAME(Date) AS DayOfWeekName,
    CASE
        WHEN DAYNAME(Date) IN ('Sat', 'Sun') THEN 1
        ELSE 0
    END AS IsWeekend
FROM cricket.consumption.date_rnage01;

SELECT *
FROM cricket.consumption.date_dim;