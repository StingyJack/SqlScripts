	
SELECT FORMAT(SUM (row_count), '###,###,###') as rows
FROM sys.dm_db_partition_stats
WHERE object_id=OBJECT_ID('dbo.TableName')   
AND (index_id=0 or index_id=1);

SELECT * 
FROM sys.dm_db_partition_stats
WHERE object_id=OBJECT_ID('TableName')   

SELECT OBJECT_ID('dbo.TableName')
SELECT OBJECT_ID('history.TableName')

SELECT * FROM sys.indexes

sp_who2

183,945
42,085,454