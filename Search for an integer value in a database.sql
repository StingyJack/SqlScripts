/*This script will find any occurence of an int value in the database*/
/*Output will be directed to the Messages window. Don't forget to look there!!!*/

SET NOCOUNT ON
DECLARE @valuetosearchfor INT, @objectOwner varchar(64)
SET @valuetosearchfor = 6690
SET @objectOwner = 'dbo'

DECLARE @potentialcolumns TABLE (id int IDENTITY, sql varchar(4000))
DECLARE @valueAsVarChar VARCHAR(9) 
SET @valueAsVarChar = CAST(@valueToSearchFor as VARCHAR(9))

INSERT INTO @potentialcolumns (sql)
SELECT 
	('if exists (select 1 from [' +
	[tabs].[table_schema] + '].[' +
	[tabs].[table_name] + 
	'] (NOLOCK) where [' + 
	[cols].[column_name] + 
	'] = ' + @valueAsVarChar + ' ) print ''SELECT * FROM [' +
	[tabs].[table_schema] + '].[' +
	[tabs].[table_name] + 
	'] (NOLOCK) WHERE [' + 
	[cols].[column_name] + 
	'] = ' + @valueAsVarChar + '''') as 'sql'
FROM information_schema.columns cols
	INNER JOIN information_schema.tables tabs
		ON cols.TABLE_CATALOG = tabs.TABLE_CATALOG
			AND cols.TABLE_SCHEMA = tabs.TABLE_SCHEMA
			AND cols.TABLE_NAME = tabs.TABLE_NAME
WHERE cols.data_type IN ('int', 'bigint')
	AND	tabs.table_schema = @objectOwner
	AND tabs.TABLE_TYPE = 'BASE TABLE'
ORDER BY tabs.table_catalog, tabs.table_name, cols.ordinal_position

DECLARE @count int
SET @count = (SELECT MAX(id) FROM @potentialcolumns)
PRINT 'Found ' + CAST(@count as varchar) + ' potential columns.'
PRINT 'Beginning scan...'
PRINT ''
PRINT 'These columns contain the values being searched for...'
PRINT ''
DECLARE @iterator int, @sql varchar(4000)
SET @iterator = 1
WHILE @iterator <= (SELECT Max(id) FROM @potentialcolumns)
BEGIN
	SET @sql = (SELECT [sql] FROM @potentialcolumns where [id] = @iterator)
	IF (@sql IS NOT NULL) and (RTRIM(LTRIM(@sql)) <> '')
	BEGIN
		--SELECT @sql --use when checking sql output
		EXEC (@sql)
	END
	SET @iterator = @iterator + 1
END

PRINT ''
PRINT 'Scan completed'





