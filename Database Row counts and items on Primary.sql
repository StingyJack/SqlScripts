
DECLARE @TableName sysname
SET @TableName = 'TableName'
 
SELECT OBJECT_NAME(object_id), SUM(row_count) AS rows
FROM sys.dm_db_partition_stats
WHERE object_id = OBJECT_ID(@TableName)
AND index_id < 2
GROUP BY OBJECT_NAME(object_id);

/*Tables with rowcounts*/
CREATE TABLE #temp (
                table_name sysname ,
                row_count INT,
                reserved_size VARCHAR(50),
                data_size VARCHAR(50),
                index_size VARCHAR(50),
                unused_size VARCHAR(50))
    SET NOCOUNT ON
INSERT     #temp
    EXEC       sp_msforeachtable "sp_spaceused '?'"
SELECT     a.table_name,
            a.row_count,
            COUNT(*) AS col_count,
            a.data_size
    FROM       #temp a
            INNER JOIN information_schema.columns b
            ON a.table_name collate database_default
    = b.table_name collate database_default
    GROUP BY   a.table_name, a.row_count, a.data_size
    ORDER BY   a.row_count desc, CAST(REPLACE(a.data_size, ' KB', '') AS integer) DESC
DROP TABLE #temp


/*objects on PRIMARY filegroup*/
SELECT DISTINCT
	o.name as 'TableName', 
	s.groupname as 'FileGroup',
	u.name as 'ObjectOwner',
	(u.name + '.' + o.name) as 'FQName'
FROM dbo.sysfilegroups s
	INNER JOIN dbo.sysindexes i (NOLOCK) 
		ON i.groupid = s.groupid
	INNER JOIN dbo.sysobjects o (NOLOCK)
		on i.id = o.id
	INNER JOIN dbo.sysusers u (NOLOCK)
		on o.uid = u.uid
WHERE o.type in ('S ','U ') --system or user table
	AND s.groupname = 'PRIMARY'
	AND ((u.name = '') 
		OR (u.name like '%'))
ORDER BY o.name

