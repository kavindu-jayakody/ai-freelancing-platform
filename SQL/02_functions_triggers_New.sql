USE AIFreelanceDB;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalculatePlatformFee (@Amount DECIMAL(12,2))
RETURNS DECIMAL(12,2)
AS
BEGIN
    IF @Amount IS NULL OR @Amount <= 0
        RETURN 0;

    RETURN ROUND(@Amount *
        CASE WHEN @Amount <= 1000 THEN 0.10
             WHEN @Amount <= 5000 THEN 0.08
             ELSE 0.06 END, 2);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_UserAverageRating (@UserID INT)
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @Avg DECIMAL(3,2);

    SELECT @Avg = CAST(AVG(CAST(r.Rating AS DECIMAL(5,2))) AS DECIMAL(3,2))
    FROM dbo.Review AS r
    WHERE r.RevieweeUserID = @UserID;

    RETURN @Avg;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_FreelancerNetEarnings (@FreelancerID INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Net DECIMAL(12,2);

    SELECT @Net = SUM(pay.Amount - pay.PlatformFee)
    FROM dbo.Payment    AS pay
    JOIN dbo.Assignment AS a  ON a.AssignmentID = pay.AssignmentID
    JOIN dbo.Proposal   AS pr ON pr.ProposalID  = a.ProposalID
    WHERE pr.FreelancerID = @FreelancerID
      AND pay.Status = 'Completed';

    RETURN ISNULL(@Net, 0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetFreelancersBySkill (@SkillID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT  f.FreelancerID,
            f.FirstName + ' ' + f.LastName AS FreelancerName,
            s.SkillName,
            fs.ProficiencyLevel,
            fs.YearsOfExperience,
            f.HourlyRate,
            f.AvgRating,
            f.AvailabilityStatus
    FROM dbo.FreelancerSkill AS fs
    JOIN dbo.Freelancer      AS f ON f.FreelancerID = fs.FreelancerID
    JOIN dbo.Skill           AS s ON s.SkillID      = fs.SkillID
    WHERE fs.SkillID = @SkillID
);
GO

CREATE OR ALTER TRIGGER dbo.trg_Assignment_AfterInsert
ON dbo.Assignment
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted       AS i
        JOIN dbo.Proposal   AS p  ON p.ProposalID = i.ProposalID
        JOIN dbo.Project    AS pr ON pr.ProjectID = p.ProjectID
        WHERE p.Status NOT IN ('Pending','Shortlisted')
           OR pr.Status <> 'Open')
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'Assignment rejected: the proposal must be Pending or Shortlisted and the project must be Open.', 1;
    END;

    IF EXISTS (
        SELECT p.ProjectID
        FROM dbo.Assignment AS a
        JOIN dbo.Proposal   AS p ON p.ProposalID = a.ProposalID
        WHERE p.ProjectID IN (SELECT p2.ProjectID
                              FROM inserted AS i2
                              JOIN dbo.Proposal AS p2 ON p2.ProposalID = i2.ProposalID)
        GROUP BY p.ProjectID
        HAVING COUNT(*) > 1)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, 'Assignment rejected: this project already has an assigned freelancer.', 1;
    END;

    UPDATE p
    SET    p.Status = 'Accepted'
    FROM   dbo.Proposal AS p
    JOIN   inserted     AS i ON i.ProposalID = p.ProposalID;

    UPDATE p
    SET    p.Status = 'Rejected'
    FROM   dbo.Proposal AS p
    WHERE  p.Status IN ('Pending','Shortlisted')
      AND  p.ProjectID IN (SELECT p2.ProjectID
                           FROM inserted AS i
                           JOIN dbo.Proposal AS p2 ON p2.ProposalID = i.ProposalID);

    UPDATE pr
    SET    pr.Status = 'In Progress'
    FROM   dbo.Project  AS pr
    JOIN   dbo.Proposal AS p ON p.ProjectID  = pr.ProjectID
    JOIN   inserted     AS i ON i.ProposalID = p.ProposalID;

    UPDATE f
    SET    f.AvailabilityStatus = 'Busy'
    FROM   dbo.Freelancer AS f
    JOIN   dbo.Proposal   AS p ON p.FreelancerID = f.FreelancerID
    JOIN   inserted       AS i ON i.ProposalID   = p.ProposalID;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Payment_AfterChange
ON dbo.Payment
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM dbo.Assignment AS a
        CROSS APPLY (SELECT SUM(p.Amount) AS Committed
                     FROM dbo.Payment AS p
                     WHERE p.AssignmentID = a.AssignmentID
                       AND p.Status IN ('Completed','Pending')) AS x
        WHERE a.AssignmentID IN (SELECT AssignmentID FROM inserted)
          AND x.Committed > a.AgreedAmount)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, 'Payment rejected: total payments would exceed the agreed assignment amount.', 1;
    END;

    UPDATE a
    SET    a.AmountPaid    = x.Paid,
           a.PaymentStatus = CASE WHEN x.Paid = 0               THEN 'Unpaid'
                                  WHEN x.Paid >= a.AgreedAmount THEN 'Fully Paid'
                                  ELSE 'Partially Paid' END
    FROM   dbo.Assignment AS a
    CROSS APPLY (SELECT ISNULL(SUM(p.Amount), 0) AS Paid
                 FROM dbo.Payment AS p
                 WHERE p.AssignmentID = a.AssignmentID
                   AND p.Status = 'Completed') AS x
    WHERE  a.AssignmentID IN (SELECT AssignmentID FROM inserted
                              UNION
                              SELECT AssignmentID FROM deleted);
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Review_AfterInsert
ON dbo.Review
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted       AS i
        JOIN dbo.Assignment AS a  ON a.AssignmentID = i.AssignmentID
        JOIN dbo.Proposal   AS p  ON p.ProposalID   = a.ProposalID
        JOIN dbo.Project    AS pr ON pr.ProjectID   = p.ProjectID
        WHERE a.Status <> 'Completed'
           OR NOT (   (i.ReviewerUserID = pr.ClientID     AND i.RevieweeUserID = p.FreelancerID)
                   OR (i.ReviewerUserID = p.FreelancerID  AND i.RevieweeUserID = pr.ClientID)))
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, 'Review rejected: only the client and freelancer of a completed assignment can review each other.', 1;
    END;

    UPDATE f
    SET    f.AvgRating = dbo.fn_UserAverageRating(f.FreelancerID)
    FROM   dbo.Freelancer AS f
    WHERE  f.FreelancerID IN (SELECT RevieweeUserID FROM inserted);

    UPDATE c
    SET    c.AvgRating = dbo.fn_UserAverageRating(c.ClientID)
    FROM   dbo.Client AS c
    WHERE  c.ClientID IN (SELECT RevieweeUserID FROM inserted);
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Assignment_AfterStatusUpdate
ON dbo.Assignment
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(Status)
        RETURN;

    UPDATE a
    SET    a.CompletedDate   = ISNULL(a.CompletedDate, CAST(GETDATE() AS DATE)),
           a.ProgressPercent = 100
    FROM   dbo.Assignment AS a
    JOIN   inserted AS i ON i.AssignmentID = a.AssignmentID
    JOIN   deleted  AS d ON d.AssignmentID = i.AssignmentID
    WHERE  i.Status = 'Completed' AND d.Status <> 'Completed';

    UPDATE pr
    SET    pr.Status = CASE i.Status WHEN 'Completed' THEN 'Completed' ELSE 'Cancelled' END
    FROM   dbo.Project  AS pr
    JOIN   dbo.Proposal AS p ON p.ProjectID    = pr.ProjectID
    JOIN   inserted     AS i ON i.ProposalID   = p.ProposalID
    JOIN   deleted      AS d ON d.AssignmentID = i.AssignmentID
    WHERE  i.Status IN ('Completed','Terminated') AND d.Status = 'Active';

    UPDATE f
    SET    f.AvailabilityStatus = 'Available'
    FROM   dbo.Freelancer AS f
    JOIN   dbo.Proposal   AS p ON p.FreelancerID = f.FreelancerID
    JOIN   inserted       AS i ON i.ProposalID   = p.ProposalID
    JOIN   deleted        AS d ON d.AssignmentID = i.AssignmentID
    WHERE  i.Status IN ('Completed','Terminated') AND d.Status = 'Active'
      AND  NOT EXISTS (SELECT 1
                       FROM dbo.Assignment AS a2
                       JOIN dbo.Proposal   AS p2 ON p2.ProposalID = a2.ProposalID
                       WHERE p2.FreelancerID = f.FreelancerID
                         AND a2.Status = 'Active');
END;
GO
