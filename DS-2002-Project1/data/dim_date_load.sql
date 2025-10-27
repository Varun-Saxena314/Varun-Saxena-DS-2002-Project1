CREATE DATABASE IF NOT EXISTS sakila_dw;
USE sakila_dw;

DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date(
  date_key int NOT NULL,
  full_date date NULL,
  date_name char(11) NOT NULL,
  date_name_us char(11) NOT NULL,
  date_name_eu char(11) NOT NULL,
  day_of_week tinyint NOT NULL,
  day_name_of_week char(10) NOT NULL,
  day_of_month tinyint NOT NULL,
  day_of_year smallint NOT NULL,
  weekday_weekend char(10) NOT NULL,
  week_of_year tinyint NOT NULL,
  month_name char(10) NOT NULL,
  month_of_year tinyint NOT NULL,
  is_last_day_of_month char(1) NOT NULL,
  calendar_quarter tinyint NOT NULL,
  calendar_year smallint NOT NULL,
  calendar_year_month char(10) NOT NULL,
  calendar_year_qtr char(10) NOT NULL,
  fiscal_month_of_year tinyint NOT NULL,
  fiscal_quarter tinyint NOT NULL,
  fiscal_year int NOT NULL,
  fiscal_year_month char(10) NOT NULL,
  fiscal_year_qtr char(10) NOT NULL,
  PRIMARY KEY (date_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DELIMITER //

DROP PROCEDURE IF EXISTS PopulateDateDimension//
CREATE PROCEDURE PopulateDateDimension(BeginDate DATETIME, EndDate DATETIME)
BEGIN
    DECLARE LastDayOfMon CHAR(1);
    DECLARE FiscalYearMonthsOffset INT;
    DECLARE DateCounter DATETIME;
    DECLARE FiscalCounter DATETIME;

    SET FiscalYearMonthsOffset = 6;
    SET DateCounter = BeginDate;

    WHILE DateCounter <= EndDate DO
        SET FiscalCounter = DATE_ADD(DateCounter, INTERVAL FiscalYearMonthsOffset MONTH);

        IF MONTH(DateCounter) = MONTH(DATE_ADD(DateCounter, INTERVAL 1 DAY)) THEN
            SET LastDayOfMon = 'N';
        ELSE
            SET LastDayOfMon = 'Y';
        END IF;

        INSERT INTO dim_date(
          date_key, full_date, date_name, date_name_us, date_name_eu,
          day_of_week, day_name_of_week, day_of_month, day_of_year,
          weekday_weekend, week_of_year, month_name, month_of_year,
          is_last_day_of_month, calendar_quarter, calendar_year,
          calendar_year_month, calendar_year_qtr,
          fiscal_month_of_year, fiscal_quarter, fiscal_year,
          fiscal_year_month, fiscal_year_qtr
        )
        VALUES (
          (YEAR(DateCounter)*10000)+(MONTH(DateCounter)*100)+DAY(DateCounter),
          DateCounter,
          CONCAT(CAST(YEAR(DateCounter) AS CHAR(4)),'/',DATE_FORMAT(DateCounter,'%m'),'/',DATE_FORMAT(DateCounter,'%d')),
          CONCAT(DATE_FORMAT(DateCounter,'%m'),'/',DATE_FORMAT(DateCounter,'%d'),'/',CAST(YEAR(DateCounter) AS CHAR(4))),
          CONCAT(DATE_FORMAT(DateCounter,'%d'),'/',DATE_FORMAT(DateCounter,'%m'),'/',CAST(YEAR(DateCounter) AS CHAR(4))),
          DAYOFWEEK(DateCounter),
          DAYNAME(DateCounter),
          DAYOFMONTH(DateCounter),
          DAYOFYEAR(DateCounter),
          CASE DAYNAME(DateCounter) WHEN 'Saturday' THEN 'Weekend' WHEN 'Sunday' THEN 'Weekend' ELSE 'Weekday' END,
          WEEKOFYEAR(DateCounter),
          MONTHNAME(DateCounter),
          MONTH(DateCounter),
          LastDayOfMon,
          QUARTER(DateCounter),
          YEAR(DateCounter),
          CONCAT(CAST(YEAR(DateCounter) AS CHAR(4)),'-',DATE_FORMAT(DateCounter,'%m')),
          CONCAT(CAST(YEAR(DateCounter) AS CHAR(4)),'Q',QUARTER(DateCounter)),
          MONTH(FiscalCounter),
          QUARTER(FiscalCounter),
          YEAR(FiscalCounter),
          CONCAT(CAST(YEAR(FiscalCounter) AS CHAR(4)),'-',DATE_FORMAT(FiscalCounter,'%m')),
          CONCAT(CAST(YEAR(FiscalCounter) AS CHAR(4)),'Q',QUARTER(FiscalCounter))
        );

        SET DateCounter = DATE_ADD(DateCounter, INTERVAL 1 DAY);
    END WHILE;
END//
DELIMITER ;

-- 3) Use Sakila’s real date range instead of hardcoding 2000–2010
SET @dmin = (SELECT DATE(MIN(rental_date)) FROM sakila.rental);
SET @dmax = (SELECT DATE(MAX(rental_date)) FROM sakila.rental);

CALL PopulateDateDimension(@dmin, @dmax);

SELECT MIN(full_date) AS BeginDate, MAX(full_date) AS EndDate, COUNT(*) AS rows_in_dim
FROM dim_date;
