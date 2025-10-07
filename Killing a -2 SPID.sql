
 --is there a -2 spid blocking?
sp_who2 'active'

---Use this query to get the UOW (a GUID) of the offending transaction:
USE MASTER
GO 
SELECT DISTINCT req_transactionUOW FROM syslockinfo

--Use the Kill command, replacing the GUID below with the req_transactionUOW obtained from the query above, to kill the offending transaction:

KILL <UOW>