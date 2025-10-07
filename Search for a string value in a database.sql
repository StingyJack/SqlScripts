/*

This script will find any text value in the database. Requires the permission to run EXEC
for sql statements that are dynamically built. The statements are of the pattern

IF EXISTS (SELECT 1 FROM [schema].[table] (NOLOCK) WHERE [column] LIKE '%searchValue%')
	PRINT 'SELECT * FROM [schema].[table] (NOLOCK) WHERE [column] LIKE ''%searchValue%'''
	
The statement is run for each column that is a string type and that is wide enough to hold
the search value and its wildcards, for each table in the schema named.

IMPORTANT - The output will be directed to the Messages window, not the results window. Don't forget to look there!!!
	
Example output is something like 

SELECT * FROM [dbo].[AllProducts] (NOLOCK) WHERE [ProductBrand] LIKE '%Rukobia%'
SELECT * FROM [dbo].[AllProducts] (NOLOCK) WHERE [ProductName] LIKE '%Rukobia%'
SELECT * FROM [dbo].[HighPriorityProducts] (NOLOCK) WHERE [Brand] LIKE '%Rukobia%'
etc...
	
*/


SET NOCOUNT ON
DECLARE @valuetosearchfor varchar(128), @objectOwner varchar(64), @smallestColumnDataLength  INT
SET @valuetosearchfor = '%Rukobia%' --should be formatted as a like search 
SET @objectOwner = 'dbo'

SET @smallestColumnDataLength = LEN(@valueToSearchFor) - 2

DECLARE @potentialcolumns TABLE (id int IDENTITY, sql varchar(4000))

INSERT INTO @potentialcolumns (sql)
SELECT 
	('if exists (select 1 from [' +	[tabs].[table_schema] + '].[' +	[tabs].[table_name] + 	'] (NOLOCK) where [' + 	[cols].[column_name] + 
	'] like ''' + @valuetosearchfor + ''' ) print ''SELECT * FROM [' +	[tabs].[table_schema] + '].[' +	[tabs].[table_name] + 	'] (NOLOCK) WHERE [' + 
	[cols].[column_name] + 	'] LIKE ''''' + @valuetosearchfor + '''''' + '''') as 'sql'
FROM information_schema.columns cols
	INNER JOIN information_schema.tables tabs
		ON cols.TABLE_CATALOG = tabs.TABLE_CATALOG
			AND cols.TABLE_SCHEMA = tabs.TABLE_SCHEMA
			AND cols.TABLE_NAME = tabs.TABLE_NAME
WHERE cols.data_type IN ('char', 'varchar', 'nvchar', 'nvarchar','text','ntext')
	AND	tabs.table_schema = @objectOwner
	AND tabs.TABLE_TYPE = 'BASE TABLE'
	AND (cols.CHARACTER_MAXIMUM_LENGTH >= @smallestColumnDataLength  OR cols.CHARACTER_MAXIMUM_LENGTH = -1)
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
		--SELECT @sql --uncomment to show sql output
		EXEC (@sql)
	END
	SET @iterator = @iterator + 1
END

PRINT ''
PRINT 'Scan completed'


