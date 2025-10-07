/*Drop and recreate all statistics*/
/*
SET NOCOUNT ON 
GO
 
create table #stat
(stat_name sysname,
stat_keys varchar(1000),
table_name varchar(100))
Go
 
DECLARE tab CURSOR
READ_ONLY
FOR SELECT table_name FROM information_schema.tables
 
DECLARE @name varchar(40)
OPEN tab
 
FETCH NEXT FROM tab INTO @name
WHILE (@@fetch_status <> -1)
BEGIN
      IF (@@fetch_status <> -2)
      BEGIN
            insert into #stat(stat_name,stat_keys) 
            EXEC sp_helpstats @name
            update #stat
            set table_name = @name
            where table_name is null
      END
      FETCH NEXT FROM tab INTO @name
END
 
CLOSE tab
DEALLOCATE tab
GO
 
PRINT 'PRINT ''<<< DROPPING STATISTICS >>>'''
GO
 select 'DROP STATISTICS ' + TABLE_NAME + '.' + STAT_NAME + '
 ' + 'GO' from #stat
GO 
PRINT 'PRINT ''<<< DROP STATISTICS COMPLETE >>>'''
GO
PRINT 'PRINT ''<<< CREATING STATISTICS >>>'''
GO
 select 'CREATE STATISTICS ' + STAT_NAME + '
 ' + 'ON MyDB..' + TABLE_NAME + '(' + STAT_KEYS + ')' + '
 ' + 'GO' from #stat
GO
PRINT 'PRINT ''<<< CREATE STATISTICS COMPLETE >>>'''
GO
*/
 


