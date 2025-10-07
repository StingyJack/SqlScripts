CREATE PROCEDURE #UtilitySearchCode
	@searchText NVARCHAR(MAX)
/*
Searches stored procs and functions in the current database to locate any instances
of the search text in the definition.

Azure SQL Database probably requires some collation handling or adjustments

Examples
-----
EXEC #UtilitySearchCode 'DrugList'



*/
AS
	DECLARE @searchTerm NVARCHAR(MAX)

	IF (LEN(@searchText) <= 0)
	BEGIN
		SELECT 'A valid search term must be provided.'
		RETURN 
	END 

	SET @searchTerm = (SELECT @searchText)
	
	IF (LEFT(@searchTerm, 1) != '%')
	BEGIN
		SET @searchTerm = (SELECT '%' + @searchTerm )
	END 
	
	IF (RIGHT(@searchTerm, 1) != '%')
	BEGIN
		SET @searchTerm = (SELECT @searchTerm + '%')
	END 
	
	SELECT 'Schema' = OBJECT_SCHEMA_NAME([object_id])
		, 'Name' = name
		, 'EXEC sp_helptext ''' + OBJECT_SCHEMA_NAME([object_id]) + '.' + name + '''' as 'Text'
	FROM sys.procedures
	WHERE OBJECT_DEFINITION([object_id]) LIKE @searchTerm
	ORDER BY name
	


GO


EXEC #UtilitySearchCode 'DBCC CHECKIDENT'

EXEC #UtilitySearchCode 'DBCC'






	SELECT 'Schema' = OBJECT_SCHEMA_NAME([object_id])
		, 'Name' = name
		, *
	FROM sys.procedures
	WHERE OBJECT_DEFINITION([object_id]) 


	SELECT ROUTINE_NAME, ROUTINE_DEFINITION
    FROM INFORMATION_SCHEMA.ROUTINES 
    WHERE ROUTINE_DEFINITION LIKE '%DBCC%' 
    AND ROUTINE_TYPE='PROCEDURE'


	SELECT OBJECT_NAME(id) 
    FROM SYSCOMMENTS 
    WHERE [text] LIKE '%DBCC%' 
    AND OBJECTPROPERTY(id, 'IsProcedure') = 1 
    GROUP BY OBJECT_NAME(id)


	SELECT OBJECT_NAME(object_id)
    FROM sys.sql_modules
    WHERE OBJECTPROPERTY(object_id, 'IsProcedure') = 1
    AND definition LIKE '%DBCC%'