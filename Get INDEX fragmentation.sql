SELECT 
    s.Name AS 'Schema'
  , t.Name AS 'Table'
  , i.Name AS 'Index'
  , ips.Avg_Fragmentation_In_Percent
  , FORMAT(SUM(ips.Page_Count), '###,###,###') AS 'Page_Count'
  , ips.index_type_desc
  --, FORMAT((SELECT SUM(ps.used_page_count) * 8
		--	FROM sys.dm_db_partition_stats ps 
		--	WHERE	i.object_id = ps.object_id 
		--		AND i.index_id = ps.index_id) 
		--	/ CAST(1024.00 AS DECIMAL(12,2))
		--, '###,###,###.##') as 'IndexSize (MB)'
  --, FORMAT((SELECT SUM(ps.row_count) FROM sys.dm_db_partition_stats ps WHERE	i.object_id = ps.object_id AND i.index_id = ps.index_id), '###,###,###.##')  as 'Row_Count'
  --, FORMAT(SUM(ps.row_count), '###,###,###') AS 'RowCount'
FROM Sys.Dm_Db_Index_Physical_Stats(DB_ID(), NULL, NULL, NULL, NULL) AS ips
    INNER JOIN Sys.Tables AS t
        ON t.Object_Id = ips.Object_Id
    INNER JOIN Sys.Schemas AS s
        ON t.Schema_Id = s.Schema_Id
    INNER JOIN Sys.Indexes AS i
        ON i.Object_Id = ips.Object_Id
           AND ips.Index_Id = i.Index_Id
	--INNER JOIN sys.dm_db_partition_stats ps
	--	ON i.object_id = ps.object_id
	--		AND i.index_id = ps.index_id
WHERE ips.Database_Id = DB_ID()
	
GROUP BY s.Name 
  , t.Name 
  --, i.object_id
  --, i.index_id
  , i.Name 
  , ips.Avg_Fragmentation_In_Percent
--  , ips.Page_Count
  , ips.index_type_desc
 -- , ps.row_count
ORDER BY 
    ips.Avg_Fragmentation_In_Percent DESC


SELECT * FROM sys.Dm_Db_Index_Physical_Stats(DB_ID(), NULL, NULL, NULL, NULL) 

SELECT object_id
	, index_id
	, index_type_desc
	, AVG(avg_fragmentation_in_percent)
	, SUM(page_count) 
FROM sys.Dm_Db_Index_Physical_Stats(DB_ID(),313623685, NULL, NULL, NULL)  
GROUP BY object_id
	, index_id
	, index_type_desc