--This transfers ownership from one user to another for all objects in @nameone users collection. 
--You must create and add the @nametwo user to the database before beginning. 
declare @name varchar(255),@nameone varchar(20),@nametwo varchar(20),@nameoneid int, @nametwoid int
set @nameone = 'oldowner' --user to change from 
set @nametwo = 'newowner' --user to change to
set @nameoneid = (select uid from sysusers where name = @nameone)

declare NAMES cursor FAST_FORWARD for 
select name from sysobjects where uid = @nameoneid

open NAMES 
fetch Next from NAMES into @name

While @@FETCH_STATUS = 0
 BEGIN
	select 'exec (sp_changeobjectowner '''+ @nameone+ '.' + @name + ''', '''+ @nametwo + ''')'
	exec ('sp_changeobjectowner '''+@nameone+ '.' + @name + ''', ''' +@nametwo + '''')
	fetch Next from NAMES into @name
 END

CLOSE NAMES
DEALLOCATE NAMES


/* random tshooting
sp_change_users_login 'report'
sp_change_users_login 'update_one', 'newuser','newuser'

*/

