USE AIFreelanceDB;
GO

CREATE ROLE AppServiceRole;      
CREATE ROLE PlatformAdminRole;   
CREATE ROLE ManagerReportRole;   
GO

GRANT EXECUTE ON dbo.sp_RegisterProject         TO AppServiceRole;
GRANT EXECUTE ON dbo.sp_AcceptProposal          TO AppServiceRole;
GRANT EXECUTE ON dbo.sp_RecordPayment           TO AppServiceRole;
GRANT EXECUTE ON dbo.sp_FindFreelancersBySkills TO AppServiceRole;
GRANT SELECT  ON dbo.vw_FreelancerProjectSummary TO AppServiceRole;
GRANT SELECT  ON dbo.vw_ClientProjectSummary     TO AppServiceRole;
GRANT SELECT, INSERT, UPDATE ON dbo.Proposal     TO AppServiceRole;
GRANT SELECT, INSERT ON dbo.Review               TO AppServiceRole;

GRANT SELECT, INSERT, UPDATE ON SCHEMA::dbo      TO PlatformAdminRole;
DENY  SELECT ON dbo.PlatformUser (PasswordHash, PasswordSalt) TO PlatformAdminRole;

GRANT SELECT  ON dbo.vw_FreelancerProjectSummary TO ManagerReportRole;
GRANT SELECT  ON dbo.vw_ClientProjectSummary     TO ManagerReportRole;
GRANT SELECT  ON dbo.vw_ProjectPaymentSummary    TO ManagerReportRole;
GRANT SELECT  ON dbo.vw_AIServiceReport          TO ManagerReportRole;
GRANT EXECUTE ON dbo.sp_GetRevenueReport         TO ManagerReportRole;
GO

SELECT 'PlatformUser' AS TableName, COUNT(*) AS TotalRows FROM dbo.PlatformUser UNION ALL
SELECT 'Freelancer',         COUNT(*) FROM dbo.Freelancer        UNION ALL
SELECT 'Client',             COUNT(*) FROM dbo.Client            UNION ALL
SELECT 'Admin',              COUNT(*) FROM dbo.Admin             UNION ALL
SELECT 'AICategory',         COUNT(*) FROM dbo.AICategory        UNION ALL
SELECT 'Skill',              COUNT(*) FROM dbo.Skill             UNION ALL
SELECT 'AIService',          COUNT(*) FROM dbo.AIService         UNION ALL
SELECT 'FreelancerSkill',    COUNT(*) FROM dbo.FreelancerSkill   UNION ALL
SELECT 'FreelancerService',  COUNT(*) FROM dbo.FreelancerService UNION ALL
SELECT 'Project',            COUNT(*) FROM dbo.Project           UNION ALL
SELECT 'ProjectSkill',       COUNT(*) FROM dbo.ProjectSkill      UNION ALL
SELECT 'ProjectRequirement', COUNT(*) FROM dbo.ProjectRequirement UNION ALL
SELECT 'Proposal',           COUNT(*) FROM dbo.Proposal          UNION ALL
SELECT 'Assignment',         COUNT(*) FROM dbo.Assignment        UNION ALL
SELECT 'Payment',            COUNT(*) FROM dbo.Payment           UNION ALL
SELECT 'Review',             COUNT(*) FROM dbo.Review            UNION ALL
SELECT 'Dispute',            COUNT(*) FROM dbo.Dispute;
GO

SELECT ProjectID, Title, Status FROM dbo.Project ORDER BY ProjectID;
SELECT ProposalID, ProjectID, FreelancerID, Status FROM dbo.Proposal ORDER BY ProjectID, ProposalID;
SELECT AssignmentID, AgreedAmount, AmountPaid, OutstandingAmount, PaymentStatus, Status FROM dbo.Assignment;
SELECT FreelancerID, FirstName, AvgRating, AvailabilityStatus FROM dbo.Freelancer;
GO

SELECT dbo.fn_CalculatePlatformFee(800)  AS FeeOn800,
       dbo.fn_CalculatePlatformFee(3000) AS FeeOn3000,
       dbo.fn_CalculatePlatformFee(8000) AS FeeOn8000;
SELECT FreelancerID, dbo.fn_UserAverageRating(FreelancerID) AS Rating,
       dbo.fn_FreelancerNetEarnings(FreelancerID) AS NetEarnings
FROM dbo.Freelancer;
SELECT * FROM dbo.fn_GetFreelancersBySkill(3) ORDER BY AvgRating DESC;
GO

SELECT * FROM dbo.vw_FreelancerProjectSummary ORDER BY NetEarnings DESC;
SELECT * FROM dbo.vw_ClientProjectSummary     ORDER BY TotalPaid DESC;
SELECT * FROM dbo.vw_ProjectPaymentSummary    ORDER BY ProjectID;
SELECT * FROM dbo.vw_AIServiceReport          ORDER BY CategoryName, ServiceName;
GO
DECLARE @PID INT, @AID INT, @PayID INT;

EXEC dbo.sp_RegisterProject
     @ClientID = 13, @ServiceID = 4,
     @Title = 'Social media sentiment tracker',
     @Description = 'Track customer sentiment about the startup on Facebook and X.',
     @Budget = 1300, @Deadline = '2027-03-31',
     @ExperienceLevel = 'Intermediate', @SkillIDs = '4,8',
     @NewProjectID = @PID OUTPUT;

INSERT INTO dbo.Proposal (ProjectID, FreelancerID, CoverLetter, BidAmount, EstimatedDays)
VALUES (@PID, 2, 'I can reuse my sentiment pipeline for Sinhala and English posts.', 1250, 20),
       (@PID, 5, 'LLM-based sentiment tracker with weekly summaries.',             1290, 15);

SELECT @AID = NULL;
DECLARE @ChosenProposal INT = (SELECT ProposalID FROM dbo.Proposal WHERE ProjectID = @PID AND FreelancerID = 2);
EXEC dbo.sp_AcceptProposal @ProposalID = @ChosenProposal, @NewAssignmentID = @AID OUTPUT;

EXEC dbo.sp_RecordPayment @AssignmentID = @AID, @Amount = 625, @PaymentType = 'Advance',
     @PaymentMethod = 'Card', @NewPaymentID = @PayID OUTPUT;

SELECT * FROM dbo.Proposal   WHERE ProjectID = @PID;          
SELECT * FROM dbo.Project    WHERE ProjectID = @PID;          
SELECT * FROM dbo.Assignment WHERE AssignmentID = @AID;       

EXEC dbo.sp_FindFreelancersBySkills @SkillIDs = '3,5', @MinRating = 4, @MatchAll = 0;
EXEC dbo.sp_FindFreelancersBySkills @SkillIDs = '3,5', @MatchAll = 1;
EXEC dbo.sp_GetRevenueReport @StartDate = '2026-06-01', @EndDate = '2026-12-31';
GO

BEGIN TRY  
    INSERT INTO dbo.Payment (AssignmentID, Amount, PlatformFee, PaymentType, PaymentMethod, Status, TransactionRef)
    VALUES (3, 500, dbo.fn_CalculatePlatformFee(500), 'Final', 'Card', 'Completed', 'TXN-TEST-OVERPAY');
END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg; END CATCH;
GO
BEGIN TRY  
    INSERT INTO dbo.Review (AssignmentID, ReviewerUserID, RevieweeUserID, Rating, Comment)
    VALUES (6, 16, 1, 5, 'Trying to review before completion');
END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg; END CATCH;
GO
BEGIN TRY   
    INSERT INTO dbo.Assignment (ProposalID, AgreedAmount, StartDate, DueDate)
    VALUES (2, 2000, '2026-06-10', '2026-07-10');
END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg; END CATCH;
GO
BEGIN TRY   
    INSERT INTO dbo.Review (AssignmentID, ReviewerUserID, RevieweeUserID, Rating) VALUES (5, 15, 3, 7);
END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg; END CATCH;
GO
BEGIN TRY   
    INSERT INTO dbo.Freelancer (FreelancerID, FirstName, LastName, Headline, HourlyRate)
    VALUES (11, 'Fake', 'Freelancer', 'Should fail', 10);
END TRY
BEGIN CATCH SELECT ERROR_NUMBER() AS ErrNo, ERROR_MESSAGE() AS ErrMsg; END CATCH;
GO

UPDATE dbo.Assignment SET Status = 'Completed' WHERE AssignmentID = 8;
SELECT p.ProjectID, p.Status FROM dbo.Project p JOIN dbo.Proposal pr ON pr.ProjectID = p.ProjectID
JOIN dbo.Assignment a ON a.ProposalID = pr.ProposalID WHERE a.AssignmentID = 8;

UPDATE dbo.Proposal SET Status = 'Withdrawn' WHERE ProposalID = 16 AND Status = 'Pending';

UPDATE dbo.Dispute SET Status = 'Resolved', ResolvedDate = CAST(GETDATE() AS DATE),
       Resolution = 'Freelancer corrected the speaker labels.'
WHERE DisputeID = 9;

DELETE FROM dbo.ProjectRequirement WHERE ProjectID = 8 AND RequirementNo = 1;

SELECT pr.ProjectID, pr.Title, pr.Budget, pr.Deadline,
       STRING_AGG(s.SkillName, ', ') AS RequiredSkills
FROM dbo.Project pr
JOIN dbo.ProjectSkill ps ON ps.ProjectID = pr.ProjectID
JOIN dbo.Skill s         ON s.SkillID    = ps.SkillID
WHERE pr.Status = 'Open'
GROUP BY pr.ProjectID, pr.Title, pr.Budget, pr.Deadline;

SELECT cat.CategoryName, f.FirstName + ' ' + f.LastName AS Freelancer, f.AvgRating
FROM dbo.Freelancer f
JOIN dbo.FreelancerSkill fs ON fs.FreelancerID = f.FreelancerID
JOIN dbo.Skill s            ON s.SkillID       = fs.SkillID
JOIN dbo.AICategory cat     ON cat.CategoryID  = s.CategoryID
WHERE f.AvgRating IS NOT NULL
GROUP BY cat.CategoryName, f.FirstName, f.LastName, f.AvgRating
ORDER BY cat.CategoryName, f.AvgRating DESC;
GO
