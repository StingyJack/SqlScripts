/*
select * from sysindexes
select * from sysobjects where xtype = 'U' order by name
select * from sysindexes where id = 1450488246 or id = 1307867726
*/

select so.name,su.name,so.id,su.uid,so.crdate from sysobjects so (nolock) inner join sysusers su (nolock) on su.uid = so.uid where xtype = 'U' 
and id not in (select distinct id from sysindexes where name like '%idx%' or name like 'PK%' and statblob is not null) 
order by su.name desc, so.name

