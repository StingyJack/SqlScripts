/* This script will defragment every index on a table and update all the statistics as well */
/* ALS 06/13/2007 */

declare @database varchar(128), @table varchar(128), @owner varchar(128)

SET @table = 'TableName'

SET @database = (SELECT DB_NAME())
SET @owner = (SELECT [name]
			FROM [dbo].[sysusers] 
			WHERE [uid] IN (SELECT [uid]
						  FROM [dbo].[sysobjects] 
						  WHERE [name] = @table
						  AND [xtype] = 'U'))

--build the list of indexes
SELECT 
@database as 'Database',
@owner as 'Owner',
@table as 'Table',
[name] as 'IndexName' 
INTO #temp
FROM dbo.sysindexes 
WHERE [id] IN
(SELECT [id]
	FROM [dbo].[sysobjects]
	WHERE [name] = @table
	AND [xtype] = 'U')
AND [rows] > 0 
order by [indid]

WHILE (SELECT COUNT(*) FROM #temp) > 0
BEGIN
	DECLARE @Index varchar(128) 
	SET @Index = (SELECT top 1 [IndexName] FROM #temp)
	SELECT 'Defragmenting index ' + @Index + ' on table ' + @owner + '.' + @table
	EXEC ('DBCC INDEXDEFRAG (''' + @database + ''',''' + @owner + '.' + @table + ''',''' + @Index + ''')')

	DELETE FROM #TEMP WHERE [IndexName] = @INdex
END

DROP TABLE #temp

SELECT 'Updating Statistics on ' + @owner + '.' + @table
EXEC ('UPDATE STATISTICS ' + @owner + '.' + @table)


