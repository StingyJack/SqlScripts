SELECT database_name, storage_in_megabytes AS DatabaseDataSpaceUsedInMB, end_time
FROM sys.resource_stats
WHERE end_time = (SELECT MAX(csq.End_time) from sys.resource_stats csq  where csq.database_name = database_name)
ORDER BY 2 DESC