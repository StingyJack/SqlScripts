
CREATE TABLE ##TAB (
	rowid int IDENTITY(1,1),
	name varchar(128), 
	owner varchar(128), 
	col varchar(128), 
	maxident int)

INSERT INTO ##tab 
SELECT ist.TABLE_NAME, ist.TABLE_SCHEMA, isc.COLUMN_NAME,0 
	FROM INFORMATION_SCHEMA.TABLES ist 
		INNER JOIN INFORMATION_SCHEMA.COLUMNS isc
			ON ist.TABLE_NAME = isc.TABLE_NAME 
				AND ist.TABLE_SCHEMA = isc.TABLE_SCHEMA
WHERE (OBJECTPROPERTY(OBJECT_ID(ist.TABLE_SCHEMA + '.' + ist.TABLE_NAME),'TableHasIdentity') =0) 
	
		)
ORDER BY ist.TABLE_SCHEMA, ist.TABLE_NAME


DECLARE @SQL varchar(4000), @rowid int 
DECLARE @table varchar(128), @owner varchar(128), @col varchar(128), @maxID int
SET @rowid = 1

WHILE @rowid <= (SELECT MAX(rowid) FROM ##tab)
BEGIN
	SET @table = (SELECT name FROM ##tab WHERE rowid = @rowid)
	SET @owner = (SELECT owner FROM ##tab WHERE rowid = @rowid)
	SET @col = (SELECT col FROM ##tab WHERE rowid = @rowid)
	--SELECT ' UPDATE ##tab SET maxident = (SELECT MAX(' + @col + ') + 1FROM ' + @owner + '.' + @table + ' '
	EXEC(' UPDATE ##tab SET maxident = (SELECT MAX(' + @col + ') + 1 FROM ' + @owner + '.' + @table + ') WHERE rowid = ' + @rowid )		

	SET @rowid = @rowid + 1
END

SELECT * from ##tab
DROP TABLE ##tab



