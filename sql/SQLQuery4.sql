Create View vw_ChurnData as
    select * from prod_Churn where Customer_Status In ('Churned', 'Stayed')


Create View vw_JoinData as
    Select * from prod_Churn where Customer_Status = 'Joined'


SELECT TOP 10 * FROM vw_ChurnData;
SELECT TOP 10 * FROM vw_JoinData;
