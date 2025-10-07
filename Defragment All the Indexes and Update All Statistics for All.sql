/* This script will defragment every index on a table and update all the statistics as well */
/* ALS 06/13/2007 */
SET NOCOUNT ON

declare @CountOfTables int, @CountOfIndexes int
declare @database varchar(128), @table varchar(128), @owner varchar(128)

SET @database = (SELECT DB_NAME())
SET @CountOfTables = 0
SET @CountOfIndexes = 0

--get the list of tables and owners
SELECT 
	[TABLE_SCHEMA] as 'OwnerName', 
	[TABLE_NAME] as 'TableName'
INTO #ListOfTables
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
and TABLE_SCHEMA = 'dbo'
--and Table_NAME LIKE '%'
ORDER BY TABLE_SCHEMA, TABLE_NAME


WHILE (SELECT COUNT(*) FROM #ListOfTables) > 0
BEGIN

	SET @table = (SELECT TOP 1 TableName FROM #ListOfTables ORDER BY OwnerName, TableName)
	SET @owner = (SELECT TOP 1 OwnerName FROM #ListOfTables WHERE TableName = @table ORDER BY OwnerName, TableName)

	SELECT 'Working on table ' + @owner + '.' + @table

	--build the list of indexes
	SELECT 
		@owner as 'Owner',
		@table as 'Table',
		[name] as 'IndexName' 
	INTO #ListOfIndexes
	FROM dbo.sysindexes 
	WHERE [id] IN
			(SELECT [id]
			FROM [dbo].[sysobjects]
			WHERE [name] = @table
			AND [xtype] = 'U')
	AND [rows] > 0 
	ORDER BY [indid]

	WHILE (SELECT COUNT(*) FROM #ListOfIndexes) > 0
	BEGIN
		DECLARE @Index varchar(128) 
		SET @Index = (SELECT top 1 [IndexName] FROM #ListOfIndexes)
		SELECT 'Defragmenting index ' + @Index + ' on table ' + @owner + '.' + @table
		EXEC ('DBCC INDEXDEFRAG (''' + @database + ''',''' + @owner + '.' + @table + ''',''' + @Index + ''')')

		DELETE FROM #ListOfIndexes WHERE [IndexName] = @Index
		SET @CountOfIndexes = @CountOfIndexes + 1
	END

	DROP TABLE #ListOfIndexes

	PRINT 'Updating Statistics on ' + @owner + '.' + @table
	EXEC ('UPDATE STATISTICS ' + @owner + '.' + @table)

	DELETE FROM #ListOfTables where TableName = @table and OwnerName = @owner
	SET @CountOfTables = @CountOfTables + 1
END

DROP TABLE #ListOfTables

SELECT 'Execution Completed, Defragmented ' + CAST(@CountOfIndexes as varchar(10)) + ' indexes on ' + CAST(@CountOfTables as varchar(10)) + ' tables.'

