DROP TABLE IF EXISTS #TableOfDates
DROP TABLE IF EXISTS #Numbers

DECLARE @now DATETIME2 = CAST(SYSUTCDATETIME() AS DATE)
DECLARE @firstDateInTheTable DATE = '2019-04-07'
DECLARE @daysFromFirstDateInTheTable int = (SELECT (DATEDIFF(DAY,@firstDateInTheTable, @now)))

 SELECT TOP (@daysFromFirstDateInTheTable) --10000 is 30 years of days
        IDENTITY(INT,1,1) as N
   INTO #Numbers
   FROM dbo.SysColumns sc1,
        dbo.SysColumns sc2

CREATE TABLE #TableOfDates(
	[fld_date] [datetime] NOT NULL,
	CONSTRAINT [PK_#TableOfDates] PRIMARY KEY CLUSTERED 
	(
		[fld_date] ASC
	) WITH FILLFACTOR = 99 
) 


INSERT INTO
      #TableOfDates
SELECT 
      DATEADD(dd,nums.n - @daysFromFirstDateInTheTable, @now) as FLD_Date
FROM #Numbers nums

SELECT 
	MIN(FLD_Date) as StartDate
	, MAX(FLD_Date) as EndDate
	, (SELECT DATEDIFF(DAY, MIN(FLD_Date), MAX(FLD_Date)) + 1) as DaysGenerated 
FROM #TableOfDates

