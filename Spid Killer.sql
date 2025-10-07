SET NOCOUNT ON

DECLARE @spids TABLE (spid INT)
DECLARE @spid INT

INSERT INTO @spids SELECT spid FROM master..sysprocesses WHERE spid > 50 AND cmd = 'AWAITING COMMAND' AND hostname = 'HR1' AND last_batch < DATEADD(ss, -20, GETDATE())

WHILE (SELECT COUNT(*) FROM @spids) > 0
BEGIN

	SET @spid = (SELECT TOP 1 spid FROM @spids)
	PRINT 'KILLING SPID ' + CAST(@spid as varchar)
	EXEC ('KILL ' + @spid)
	DELETE FROM @spids WHERE spid = @spid
END 