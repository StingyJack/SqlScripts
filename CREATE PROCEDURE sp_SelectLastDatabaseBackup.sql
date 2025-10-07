Create proc sp_SelectLastDatabaseBackup
as
select max(isnull(datediff(dd,b.backup_start_date,getdate()),0)) 
as 'Number of Days since last backup',
b.type as  'Backup type (D-database,L-log)', b.backup_size, d.name 
as database_name
from  master..sysdatabases d with (nolock)
left join msdb..backupset b  with (nolock) 
on d.name = b.database_name 
and b.backup_start_date = (select max(backup_start_date) 
                                   from msdb..backupset b2 
                                   where b.database_name = b2.database_name
                                  and b2.type = 'D')
where d.name != 'tempdb'
group by d.name, b.type, b.backup_size
union all
select max(isnull(datediff(dd,b.backup_start_date,getdate()),0)) 
as 'Number of Days since last backup',
b.type as  'Backup type (D-database,L-log)', b.backup_size, d.name 
as database_name
from  master..sysdatabases d with (nolock)
join msdb..backupset b  with (nolock) 
on d.name = b.database_name
and b.backup_start_date = (select max(backup_start_date) 
                                   from msdb..backupset b2 
                                   where b.database_name = b2.database_name
                                   and b2.type = 'L')
group by d.name, b.type, b.backup_size
order by d.name,b.type   -- optional
