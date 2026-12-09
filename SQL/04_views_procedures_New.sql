USE AIFreelanceDB;
GO
CREATE OR ALTER VIEW dbo.vw_FreelancerProjectSummary
AS
SELECT f.FreelancerID,
f.FirstName+' '+f.LastName AS FreelancerName,
f.Headline,
f.HourlyRate,
f.AvgRating,
f.AvailabilityStatus,
ISNULL(pp.TotalProposals,0) AS TotalProposals,
ISNULL(pp.AcceptedProposals,0) AS AcceptedProposals,
ISNULL(aa.ActiveAssignments,0) AS ActiveAssignments,
ISNULL(aa.CompletedAssignments,0) AS CompletedAssignments,
ISNULL(aa.TotalContractValue,0) AS TotalContractValue,
dbo.fn_FreelancerNetEarnings(f.FreelancerID) AS NetEarnings
FROM dbo.Freelancer AS f
OUTER APPLY (SELECT COUNT(*) AS TotalProposals,
SUM(CASE WHEN p.Status='Accepted' THEN 1 ELSE 0 END) AS AcceptedProposals
FROM dbo.Proposal AS p
WHERE p.FreelancerID=f.FreelancerID) AS pp
OUTER APPLY (SELECT SUM(CASE WHEN a.Status='Active' THEN 1 ELSE 0 END) AS ActiveAssignments,
SUM(CASE WHEN a.Status='Completed' THEN 1 ELSE 0 END) AS CompletedAssignments,
SUM(a.AgreedAmount) AS TotalContractValue
FROM dbo.Assignment AS a
JOIN dbo.Proposal AS p ON p.ProposalID=a.ProposalID
WHERE p.FreelancerID=f.FreelancerID) AS aa;
GO
CREATE OR ALTER VIEW dbo.vw_ClientProjectSummary
AS
SELECT c.ClientID,
c.ClientName,
c.ClientType,
c.Industry,
c.AvgRating,
COUNT(pr.ProjectID) AS ProjectsPosted,
SUM(CASE WHEN pr.Status='Open' THEN 1 ELSE 0 END) AS OpenProjects,
SUM(CASE WHEN pr.Status='In Progress' THEN 1 ELSE 0 END) AS InProgressProjects,
SUM(CASE WHEN pr.Status='Completed' THEN 1 ELSE 0 END) AS CompletedProjects,
ISNULL(SUM(pr.Budget),0) AS TotalBudget,
ISNULL(SUM(asg.AmountPaid),0) AS TotalPaid,
ISNULL(SUM(asg.OutstandingAmount),0) AS TotalOutstanding
FROM dbo.Client AS c
LEFT JOIN dbo.Project AS pr ON pr.ClientID=c.ClientID
LEFT JOIN (SELECT p.ProjectID,a.AmountPaid,a.OutstandingAmount
FROM dbo.Assignment AS a
JOIN dbo.Proposal AS p ON p.ProposalID=a.ProposalID) AS asg
ON asg.ProjectID=pr.ProjectID
GROUP BY c.ClientID,c.ClientName,c.ClientType,c.Industry,c.AvgRating;
GO
CREATE OR ALTER VIEW dbo.vw_ProjectPaymentSummary
AS
SELECT pr.ProjectID,
pr.Title,
c.ClientName,
f.FirstName+' '+f.LastName AS FreelancerName,
pr.Status AS ProjectStatus,
a.AssignmentID,
a.AgreedAmount,
a.AmountPaid,
a.OutstandingAmount,
a.PaymentStatus,
ISNULL(ps.PaymentCount,0) AS CompletedPayments,
ISNULL(ps.TotalFees,0) AS PlatformFeesEarned,
ps.LastPaymentDate
FROM dbo.Assignment AS a
JOIN dbo.Proposal AS p ON p.ProposalID=a.ProposalID
JOIN dbo.Project AS pr ON pr.ProjectID=p.ProjectID
JOIN dbo.Client AS c ON c.ClientID=pr.ClientID
JOIN dbo.Freelancer AS f ON f.FreelancerID=p.FreelancerID
OUTER APPLY (SELECT COUNT(*) AS PaymentCount,
SUM(pay.PlatformFee) AS TotalFees,
MAX(pay.PaymentDate) AS LastPaymentDate
FROM dbo.Payment AS pay
WHERE pay.AssignmentID=a.AssignmentID
AND pay.Status='Completed') AS ps;
GO
CREATE OR ALTER VIEW dbo.vw_AIServiceReport
AS
SELECT cat.CategoryName,
s.ServiceID,
s.ServiceName,
ISNULL(sup.FreelancersOffering,0) AS FreelancersOffering,
sup.AvgFixedRate,
ISNULL(dem.ProjectsPosted,0) AS ProjectsPosted,
ISNULL(dem.ProjectsCompleted,0) AS ProjectsCompleted,
ISNULL(dem.TotalBudget,0) AS TotalBudget,
ISNULL(dem.TotalAgreedValue,0) AS TotalAgreedValue
FROM dbo.AIService AS s
JOIN dbo.AICategory AS cat ON cat.CategoryID=s.CategoryID
OUTER APPLY (SELECT COUNT(*) AS FreelancersOffering,
CAST(AVG(CASE WHEN fs.PricingModel='Fixed' THEN fs.Rate END) AS DECIMAL(10,2)) AS AvgFixedRate
FROM dbo.FreelancerService AS fs
WHERE fs.ServiceID=s.ServiceID) AS sup
OUTER APPLY (SELECT COUNT(*) AS ProjectsPosted,
SUM(CASE WHEN pr.Status='Completed' THEN 1 ELSE 0 END) AS ProjectsCompleted,
SUM(pr.Budget) AS TotalBudget,
SUM(a.AgreedAmount) AS TotalAgreedValue
FROM dbo.Project AS pr
LEFT JOIN dbo.Proposal AS p ON p.ProjectID=pr.ProjectID AND p.Status='Accepted'
LEFT JOIN dbo.Assignment AS a ON a.ProposalID=p.ProposalID
WHERE pr.ServiceID=s.ServiceID) AS dem;
GO
CREATE OR ALTER PROCEDURE dbo.sp_RegisterProject
@ClientID INT,
@ServiceID INT=NULL,
@Title VARCHAR(150),
@Description VARCHAR(2000),
@Budget DECIMAL(12,2),
@Deadline DATE,
@ExperienceLevel VARCHAR(12)='Intermediate',
@SkillIDs VARCHAR(200)=NULL,
@NewProjectID INT OUTPUT
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Client c JOIN dbo.PlatformUser u ON u.UserID=c.ClientID
WHERE c.ClientID=@ClientID AND u.AccountStatus='Active')
THROW 50010,'Client does not exist or the account is not active.',1;

IF @Deadline<=CAST(GETDATE() AS DATE)
THROW 50011,'Deadline must be a future date.',1;

IF @SkillIDs IS NOT NULL AND EXISTS (
SELECT 1 FROM STRING_SPLIT(@SkillIDs,',') AS ss
WHERE TRY_CAST(LTRIM(RTRIM(ss.value)) AS INT) IS NULL
OR NOT EXISTS (SELECT 1 FROM dbo.Skill sk WHERE sk.SkillID=TRY_CAST(LTRIM(RTRIM(ss.value)) AS INT)))
THROW 50012,'One or more skill IDs are invalid.',1;

BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO dbo.Project (ClientID,ServiceID,Title,Description,Budget,ExperienceLevel,Deadline)
VALUES (@ClientID,@ServiceID,@Title,@Description,@Budget,@ExperienceLevel,@Deadline);

SET @NewProjectID=SCOPE_IDENTITY();

IF @SkillIDs IS NOT NULL
INSERT INTO dbo.ProjectSkill (ProjectID,SkillID)
SELECT DISTINCT @NewProjectID,CAST(LTRIM(RTRIM(value)) AS INT)
FROM STRING_SPLIT(@SkillIDs,',');

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_AcceptProposal
@ProposalID INT,
@StartDate DATE=NULL,
@NewAssignmentID INT OUTPUT
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Bid DECIMAL(12,2),@Days SMALLINT;

SELECT @Bid=BidAmount,@Days=EstimatedDays
FROM dbo.Proposal
WHERE ProposalID=@ProposalID;

IF @Bid IS NULL
THROW 50020,'Proposal not found.',1;

SET @StartDate=ISNULL(@StartDate,CAST(GETDATE() AS DATE));

INSERT INTO dbo.Assignment (ProposalID,AgreedAmount,StartDate,DueDate)
VALUES (@ProposalID,@Bid,@StartDate,DATEADD(DAY,@Days,@StartDate));

SET @NewAssignmentID=SCOPE_IDENTITY();
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_RecordPayment
@AssignmentID INT,
@Amount DECIMAL(12,2),
@PaymentType VARCHAR(10),
@PaymentMethod VARCHAR(15),
@Status VARCHAR(10)='Completed',
@NewPaymentID INT OUTPUT
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF NOT EXISTS (SELECT 1 FROM dbo.Assignment WHERE AssignmentID=@AssignmentID AND Status<>'Terminated')
THROW 50030,'Assignment not found or terminated.',1;

DECLARE @Ref VARCHAR(30)=
'TXN-'+CONVERT(VARCHAR(8),GETDATE(),112)+'-'+
RIGHT('0000'+CAST(ISNULL(IDENT_CURRENT('dbo.Payment'),0)+1 AS VARCHAR(10)),4);

INSERT INTO dbo.Payment (AssignmentID,Amount,PlatformFee,PaymentType,PaymentMethod,Status,TransactionRef)
VALUES (@AssignmentID,@Amount,dbo.fn_CalculatePlatformFee(@Amount),@PaymentType,@PaymentMethod,@Status,@Ref);

SET @NewPaymentID=SCOPE_IDENTITY();
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_GetRevenueReport
@StartDate DATE,
@EndDate DATE
AS
BEGIN
SET NOCOUNT ON;

IF @EndDate<@StartDate
THROW 50040,'End date must be on or after start date.',1;

SELECT YEAR(pay.PaymentDate) AS [Year],
MONTH(pay.PaymentDate) AS [Month],
COUNT(*) AS Payments,
SUM(pay.Amount) AS GrossVolume,
SUM(pay.PlatformFee) AS PlatformRevenue,
SUM(pay.Amount-pay.PlatformFee) AS PaidToFreelancers
FROM dbo.Payment AS pay
WHERE pay.Status='Completed'
AND pay.PaymentDate BETWEEN @StartDate AND @EndDate
GROUP BY YEAR(pay.PaymentDate),MONTH(pay.PaymentDate)
ORDER BY [Year],[Month];

SELECT ISNULL(cat.CategoryName,'Unclassified') AS CategoryName,
COUNT(*) AS Payments,
SUM(pay.Amount) AS GrossVolume,
SUM(pay.PlatformFee) AS PlatformRevenue
FROM dbo.Payment AS pay
JOIN dbo.Assignment AS a ON a.AssignmentID=pay.AssignmentID
JOIN dbo.Proposal AS p ON p.ProposalID=a.ProposalID
JOIN dbo.Project AS pr ON pr.ProjectID=p.ProjectID
LEFT JOIN dbo.AIService AS s ON s.ServiceID=pr.ServiceID
LEFT JOIN dbo.AICategory AS cat ON cat.CategoryID=s.CategoryID
WHERE pay.Status='Completed'
AND pay.PaymentDate BETWEEN @StartDate AND @EndDate
GROUP BY cat.CategoryName
ORDER BY PlatformRevenue DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.sp_FindFreelancersBySkills
@SkillIDs VARCHAR(200),
@MinRating DECIMAL(3,2)=0,
@MatchAll BIT=0
AS
BEGIN
SET NOCOUNT ON;

DECLARE @Wanted TABLE (SkillID INT PRIMARY KEY);
INSERT INTO @Wanted (SkillID)
SELECT DISTINCT TRY_CAST(LTRIM(RTRIM(value)) AS INT)
FROM STRING_SPLIT(@SkillIDs,',')
WHERE TRY_CAST(LTRIM(RTRIM(value)) AS INT) IS NOT NULL;

DECLARE @WantedCount INT=(SELECT COUNT(*) FROM @Wanted);

SELECT f.FreelancerID,
f.FirstName+' '+f.LastName AS FreelancerName,
f.Headline,
f.HourlyRate,
f.AvgRating,
f.AvailabilityStatus,
COUNT(fs.SkillID) AS MatchedSkills,
STRING_AGG(s.SkillName,', ') AS MatchedSkillNames
FROM dbo.Freelancer AS f
JOIN dbo.FreelancerSkill AS fs ON fs.FreelancerID=f.FreelancerID
JOIN @Wanted AS w ON w.SkillID=fs.SkillID
JOIN dbo.Skill AS s ON s.SkillID=fs.SkillID
JOIN dbo.PlatformUser AS u ON u.UserID=f.FreelancerID
WHERE u.AccountStatus='Active'
AND ISNULL(f.AvgRating,0)>=@MinRating
GROUP BY f.FreelancerID,f.FirstName,f.LastName,f.Headline,f.HourlyRate,f.AvgRating,f.AvailabilityStatus
HAVING @MatchAll=0 OR COUNT(fs.SkillID)=@WantedCount
ORDER BY MatchedSkills DESC,f.AvgRating DESC,f.HourlyRate ASC;
END;
GO