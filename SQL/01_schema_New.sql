USE master;
GO

IF DB_ID(N'AIFreelanceDB') IS NOT NULL
BEGIN
    ALTER DATABASE AIFreelanceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AIFreelanceDB;
END
GO

CREATE DATABASE AIFreelanceDB;
GO

USE AIFreelanceDB;
GO

CREATE TABLE dbo.PlatformUser (
    UserID          INT IDENTITY(1,1)  NOT NULL,
    Email           VARCHAR(120)       NOT NULL,
    PasswordHash    VARBINARY(32)      NOT NULL,          
    PasswordSalt    UNIQUEIDENTIFIER   NOT NULL CONSTRAINT DF_User_Salt DEFAULT NEWID(),
    Phone           VARCHAR(20)        NULL,
    City            VARCHAR(60)        NULL,
    Country         VARCHAR(60)        NOT NULL,
    UserType        VARCHAR(10)        NOT NULL,
    AccountStatus   VARCHAR(12)        NOT NULL CONSTRAINT DF_User_Status DEFAULT 'Active',
    CreatedAt       DATETIME2(0)       NOT NULL CONSTRAINT DF_User_Created DEFAULT SYSDATETIME(),
    CONSTRAINT PK_PlatformUser PRIMARY KEY (UserID),
    CONSTRAINT UQ_PlatformUser_Email UNIQUE (Email),
    CONSTRAINT UQ_PlatformUser_IdType UNIQUE (UserID, UserType),   
    CONSTRAINT CK_PlatformUser_Email CHECK (Email LIKE '%_@_%._%'),
    CONSTRAINT CK_PlatformUser_Type CHECK (UserType IN ('Freelancer','Client')),
    CONSTRAINT CK_PlatformUser_Status CHECK (AccountStatus IN ('Active','Suspended','Deactivated'))
);
GO

CREATE TABLE dbo.Freelancer (
    FreelancerID        INT            NOT NULL,
    UserType            AS CAST('Freelancer' AS VARCHAR(10)) PERSISTED,
    FirstName           VARCHAR(50)    NOT NULL,
    LastName            VARCHAR(50)    NOT NULL,
    Headline            VARCHAR(120)   NOT NULL,
    Bio                 VARCHAR(1000)  NULL,
    HourlyRate          DECIMAL(8,2)   NOT NULL,
    ExperienceYears     TINYINT        NOT NULL CONSTRAINT DF_Freelancer_Exp DEFAULT 0,
    AvailabilityStatus  VARCHAR(12)    NOT NULL CONSTRAINT DF_Freelancer_Avail DEFAULT 'Available',
    PortfolioURL        VARCHAR(200)   NULL,
    AvgRating           DECIMAL(3,2)   NULL,               
    CONSTRAINT PK_Freelancer PRIMARY KEY (FreelancerID),
    CONSTRAINT FK_Freelancer_User FOREIGN KEY (FreelancerID, UserType)
        REFERENCES dbo.PlatformUser (UserID, UserType),
    CONSTRAINT CK_Freelancer_Rate CHECK (HourlyRate > 0),
    CONSTRAINT CK_Freelancer_Exp CHECK (ExperienceYears BETWEEN 0 AND 50),
    CONSTRAINT CK_Freelancer_Avail CHECK (AvailabilityStatus IN ('Available','Busy','Unavailable')),
    CONSTRAINT CK_Freelancer_Rating CHECK (AvgRating IS NULL OR AvgRating BETWEEN 1 AND 5)
);
GO

CREATE TABLE dbo.Client (
    ClientID        INT            NOT NULL,
    UserType        AS CAST('Client' AS VARCHAR(10)) PERSISTED,
    ClientName      VARCHAR(100)   NOT NULL,
    ClientType      VARCHAR(12)    NOT NULL,
    Industry        VARCHAR(60)    NOT NULL,
    Website         VARCHAR(200)   NULL,
    CompanyRegNo    VARCHAR(30)    NULL,
    AvgRating       DECIMAL(3,2)   NULL,                   
    CONSTRAINT PK_Client PRIMARY KEY (ClientID),
    CONSTRAINT FK_Client_User FOREIGN KEY (ClientID, UserType)
        REFERENCES dbo.PlatformUser (UserID, UserType),
    CONSTRAINT CK_Client_Type CHECK (ClientType IN ('Individual','Organization')),
    CONSTRAINT CK_Client_RegNo CHECK (ClientType = 'Individual' OR CompanyRegNo IS NOT NULL),
    CONSTRAINT CK_Client_Rating CHECK (AvgRating IS NULL OR AvgRating BETWEEN 1 AND 5)
);
GO

CREATE TABLE dbo.Admin (
    AdminID     INT IDENTITY(1,1)  NOT NULL,
    FullName    VARCHAR(100)       NOT NULL,
    Email       VARCHAR(120)       NOT NULL,
    Phone       VARCHAR(20)        NULL,
    AdminRole   VARCHAR(20)        NOT NULL,
    IsActive    BIT                NOT NULL CONSTRAINT DF_Admin_Active DEFAULT 1,
    CreatedAt   DATETIME2(0)       NOT NULL CONSTRAINT DF_Admin_Created DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Admin PRIMARY KEY (AdminID),
    CONSTRAINT UQ_Admin_Email UNIQUE (Email),
    CONSTRAINT CK_Admin_Role CHECK (AdminRole IN
        ('Super Admin','Account Manager','Finance Officer','Support Agent','Platform Manager'))
);
GO

CREATE TABLE dbo.AICategory (
    CategoryID      INT IDENTITY(1,1)  NOT NULL,
    CategoryName    VARCHAR(60)        NOT NULL,
    Description     VARCHAR(300)       NULL,
    CONSTRAINT PK_AICategory PRIMARY KEY (CategoryID),
    CONSTRAINT UQ_AICategory_Name UNIQUE (CategoryName)
);
GO

CREATE TABLE dbo.Skill (
    SkillID     INT IDENTITY(1,1)  NOT NULL,
    SkillName   VARCHAR(80)        NOT NULL,
    CategoryID  INT                NOT NULL,
    Description VARCHAR(300)       NULL,
    CONSTRAINT PK_Skill PRIMARY KEY (SkillID),
    CONSTRAINT UQ_Skill_Name UNIQUE (SkillName),
    CONSTRAINT FK_Skill_Category FOREIGN KEY (CategoryID) REFERENCES dbo.AICategory (CategoryID)
);
GO

CREATE TABLE dbo.AIService (
    ServiceID   INT IDENTITY(1,1)  NOT NULL,
    ServiceName VARCHAR(100)       NOT NULL,
    CategoryID  INT                NOT NULL,
    Description VARCHAR(400)       NULL,
    IsActive    BIT                NOT NULL CONSTRAINT DF_Service_Active DEFAULT 1,
    CONSTRAINT PK_AIService PRIMARY KEY (ServiceID),
    CONSTRAINT UQ_AIService_Name UNIQUE (ServiceName),
    CONSTRAINT FK_AIService_Category FOREIGN KEY (CategoryID) REFERENCES dbo.AICategory (CategoryID)
);
GO

CREATE TABLE dbo.FreelancerSkill (
    FreelancerID        INT          NOT NULL,
    SkillID             INT          NOT NULL,
    ProficiencyLevel    VARCHAR(12)  NOT NULL,
    YearsOfExperience   TINYINT      NOT NULL CONSTRAINT DF_FS_Years DEFAULT 0,
    CONSTRAINT PK_FreelancerSkill PRIMARY KEY (FreelancerID, SkillID),
    CONSTRAINT FK_FS_Freelancer FOREIGN KEY (FreelancerID) REFERENCES dbo.Freelancer (FreelancerID) ON DELETE CASCADE,
    CONSTRAINT FK_FS_Skill FOREIGN KEY (SkillID) REFERENCES dbo.Skill (SkillID),
    CONSTRAINT CK_FS_Level CHECK (ProficiencyLevel IN ('Beginner','Intermediate','Advanced','Expert')),
    CONSTRAINT CK_FS_Years CHECK (YearsOfExperience BETWEEN 0 AND 50)
);
GO

CREATE TABLE dbo.FreelancerService (
    FreelancerID    INT           NOT NULL,
    ServiceID       INT           NOT NULL,
    PricingModel    VARCHAR(8)    NOT NULL,
    Rate            DECIMAL(10,2) NOT NULL,
    DeliveryDays    SMALLINT      NOT NULL,
    CONSTRAINT PK_FreelancerService PRIMARY KEY (FreelancerID, ServiceID),
    CONSTRAINT FK_FSv_Freelancer FOREIGN KEY (FreelancerID) REFERENCES dbo.Freelancer (FreelancerID) ON DELETE CASCADE,
    CONSTRAINT FK_FSv_Service FOREIGN KEY (ServiceID) REFERENCES dbo.AIService (ServiceID),
    CONSTRAINT CK_FSv_Model CHECK (PricingModel IN ('Fixed','Hourly')),
    CONSTRAINT CK_FSv_Rate CHECK (Rate > 0),
    CONSTRAINT CK_FSv_Days CHECK (DeliveryDays BETWEEN 1 AND 365)
);
GO

CREATE TABLE dbo.Project (
    ProjectID       INT IDENTITY(1,1)  NOT NULL,
    ClientID        INT                NOT NULL,
    ServiceID       INT                NULL,
    Title           VARCHAR(150)       NOT NULL,
    Description     VARCHAR(2000)      NOT NULL,
    Budget          DECIMAL(12,2)      NOT NULL,
    ExperienceLevel VARCHAR(12)        NOT NULL CONSTRAINT DF_Project_Level DEFAULT 'Intermediate',
    PostedDate      DATE               NOT NULL CONSTRAINT DF_Project_Posted DEFAULT CAST(GETDATE() AS DATE),
    Deadline        DATE               NOT NULL,
    Status          VARCHAR(12)        NOT NULL CONSTRAINT DF_Project_Status DEFAULT 'Open',
    CONSTRAINT PK_Project PRIMARY KEY (ProjectID),
    CONSTRAINT FK_Project_Client FOREIGN KEY (ClientID) REFERENCES dbo.Client (ClientID),
    CONSTRAINT FK_Project_Service FOREIGN KEY (ServiceID) REFERENCES dbo.AIService (ServiceID),
    CONSTRAINT CK_Project_Budget CHECK (Budget > 0),
    CONSTRAINT CK_Project_Dates CHECK (Deadline > PostedDate),
    CONSTRAINT CK_Project_Level CHECK (ExperienceLevel IN ('Entry','Intermediate','Expert')),
    CONSTRAINT CK_Project_Status CHECK (Status IN ('Open','In Progress','Completed','Cancelled'))
);
GO

CREATE TABLE dbo.ProjectSkill (
    ProjectID       INT          NOT NULL,
    SkillID         INT          NOT NULL,
    RequiredLevel   VARCHAR(12)  NOT NULL CONSTRAINT DF_PS_Level DEFAULT 'Intermediate',
    CONSTRAINT PK_ProjectSkill PRIMARY KEY (ProjectID, SkillID),
    CONSTRAINT FK_PS_Project FOREIGN KEY (ProjectID) REFERENCES dbo.Project (ProjectID) ON DELETE CASCADE,
    CONSTRAINT FK_PS_Skill FOREIGN KEY (SkillID) REFERENCES dbo.Skill (SkillID),
    CONSTRAINT CK_PS_Level CHECK (RequiredLevel IN ('Beginner','Intermediate','Advanced','Expert'))
);
GO

CREATE TABLE dbo.ProjectRequirement (
    ProjectID       INT           NOT NULL,
    RequirementNo   TINYINT       NOT NULL,
    RequirementText VARCHAR(500)  NOT NULL,
    Priority        VARCHAR(12)   NOT NULL CONSTRAINT DF_PR_Priority DEFAULT 'Must Have',
    CONSTRAINT PK_ProjectRequirement PRIMARY KEY (ProjectID, RequirementNo),
    CONSTRAINT FK_PR_Project FOREIGN KEY (ProjectID) REFERENCES dbo.Project (ProjectID) ON DELETE CASCADE,
    CONSTRAINT CK_PR_Priority CHECK (Priority IN ('Must Have','Should Have','Nice to Have')),
    CONSTRAINT CK_PR_No CHECK (RequirementNo >= 1)
);
GO

CREATE TABLE dbo.Proposal (
    ProposalID      INT IDENTITY(1,1)  NOT NULL,
    ProjectID       INT                NOT NULL,
    FreelancerID    INT                NOT NULL,
    CoverLetter     VARCHAR(2000)      NOT NULL,
    BidAmount       DECIMAL(12,2)      NOT NULL,
    EstimatedDays   SMALLINT           NOT NULL,
    SubmittedDate   DATE               NOT NULL CONSTRAINT DF_Proposal_Date DEFAULT CAST(GETDATE() AS DATE),
    Status          VARCHAR(12)        NOT NULL CONSTRAINT DF_Proposal_Status DEFAULT 'Pending',
    CONSTRAINT PK_Proposal PRIMARY KEY (ProposalID),
    CONSTRAINT UQ_Proposal_ProjectFreelancer UNIQUE (ProjectID, FreelancerID),  
    CONSTRAINT FK_Proposal_Project FOREIGN KEY (ProjectID) REFERENCES dbo.Project (ProjectID),
    CONSTRAINT FK_Proposal_Freelancer FOREIGN KEY (FreelancerID) REFERENCES dbo.Freelancer (FreelancerID),
    CONSTRAINT CK_Proposal_Bid CHECK (BidAmount > 0),
    CONSTRAINT CK_Proposal_Days CHECK (EstimatedDays BETWEEN 1 AND 365),
    CONSTRAINT CK_Proposal_Status CHECK (Status IN ('Pending','Shortlisted','Accepted','Rejected','Withdrawn'))
);
GO

CREATE TABLE dbo.Assignment (
    AssignmentID        INT IDENTITY(1,1)  NOT NULL,
    ProposalID          INT                NOT NULL,
    AgreedAmount        DECIMAL(12,2)      NOT NULL,
    StartDate           DATE               NOT NULL,
    DueDate             DATE               NOT NULL,
    CompletedDate       DATE               NULL,
    ProgressPercent     TINYINT            NOT NULL CONSTRAINT DF_Asg_Progress DEFAULT 0,
    Status              VARCHAR(12)        NOT NULL CONSTRAINT DF_Asg_Status DEFAULT 'Active',
    AmountPaid          DECIMAL(12,2)      NOT NULL CONSTRAINT DF_Asg_Paid DEFAULT 0,      
    PaymentStatus       VARCHAR(14)        NOT NULL CONSTRAINT DF_Asg_PayStatus DEFAULT 'Unpaid', 
    OutstandingAmount   AS (AgreedAmount - AmountPaid),
    CONSTRAINT PK_Assignment PRIMARY KEY (AssignmentID),
    CONSTRAINT UQ_Assignment_Proposal UNIQUE (ProposalID),                  
    CONSTRAINT FK_Assignment_Proposal FOREIGN KEY (ProposalID) REFERENCES dbo.Proposal (ProposalID),
    CONSTRAINT CK_Asg_Amount CHECK (AgreedAmount > 0),
    CONSTRAINT CK_Asg_Dates CHECK (DueDate >= StartDate AND (CompletedDate IS NULL OR CompletedDate >= StartDate)),
    CONSTRAINT CK_Asg_Progress CHECK (ProgressPercent BETWEEN 0 AND 100),
    CONSTRAINT CK_Asg_Status CHECK (Status IN ('Active','Completed','Terminated')),
    CONSTRAINT CK_Asg_Paid CHECK (AmountPaid >= 0 AND AmountPaid <= AgreedAmount),
    CONSTRAINT CK_Asg_PayStatus CHECK (PaymentStatus IN ('Unpaid','Partially Paid','Fully Paid'))
);
GO

CREATE TABLE dbo.Payment (
    PaymentID       INT IDENTITY(1,1)  NOT NULL,
    AssignmentID    INT                NOT NULL,
    Amount          DECIMAL(12,2)      NOT NULL,
    PlatformFee     DECIMAL(12,2)      NOT NULL,
    PaymentType     VARCHAR(10)        NOT NULL,
    PaymentMethod   VARCHAR(15)        NOT NULL,
    PaymentDate     DATE               NOT NULL CONSTRAINT DF_Payment_Date DEFAULT CAST(GETDATE() AS DATE),
    Status          VARCHAR(10)        NOT NULL CONSTRAINT DF_Payment_Status DEFAULT 'Pending',
    TransactionRef  VARCHAR(30)        NOT NULL,
    CONSTRAINT PK_Payment PRIMARY KEY (PaymentID),
    CONSTRAINT UQ_Payment_TxnRef UNIQUE (TransactionRef),
    CONSTRAINT FK_Payment_Assignment FOREIGN KEY (AssignmentID) REFERENCES dbo.Assignment (AssignmentID),
    CONSTRAINT CK_Payment_Amount CHECK (Amount > 0),
    CONSTRAINT CK_Payment_Fee CHECK (PlatformFee >= 0 AND PlatformFee < Amount),
    CONSTRAINT CK_Payment_Type CHECK (PaymentType IN ('Advance','Milestone','Final')),
    CONSTRAINT CK_Payment_Method CHECK (PaymentMethod IN ('Card','Bank Transfer','PayPal','Wallet')),
    CONSTRAINT CK_Payment_Status CHECK (Status IN ('Pending','Completed','Failed','Refunded'))
);
GO

CREATE TABLE dbo.Review (
    ReviewID        INT IDENTITY(1,1)  NOT NULL,
    AssignmentID    INT                NOT NULL,
    ReviewerUserID  INT                NOT NULL,
    RevieweeUserID  INT                NOT NULL,
    Rating          TINYINT            NOT NULL,
    Comment         VARCHAR(1000)      NULL,
    ReviewDate      DATE               NOT NULL CONSTRAINT DF_Review_Date DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT PK_Review PRIMARY KEY (ReviewID),
    CONSTRAINT UQ_Review_AsgReviewer UNIQUE (AssignmentID, ReviewerUserID),
    CONSTRAINT FK_Review_Assignment FOREIGN KEY (AssignmentID) REFERENCES dbo.Assignment (AssignmentID),
    CONSTRAINT FK_Review_Reviewer FOREIGN KEY (ReviewerUserID) REFERENCES dbo.PlatformUser (UserID),
    CONSTRAINT FK_Review_Reviewee FOREIGN KEY (RevieweeUserID) REFERENCES dbo.PlatformUser (UserID),
    CONSTRAINT CK_Review_Rating CHECK (Rating BETWEEN 1 AND 5),
    CONSTRAINT CK_Review_NotSelf CHECK (ReviewerUserID <> RevieweeUserID)
);
GO

CREATE TABLE dbo.Dispute (
    DisputeID       INT IDENTITY(1,1)  NOT NULL,
    AssignmentID    INT                NOT NULL,
    RaisedByUserID  INT                NOT NULL,
    AdminID         INT                NULL,
    DisputeType     VARCHAR(15)        NOT NULL,
    Description     VARCHAR(1000)      NOT NULL,
    Status          VARCHAR(12)        NOT NULL CONSTRAINT DF_Dispute_Status DEFAULT 'Open',
    RaisedDate      DATE               NOT NULL CONSTRAINT DF_Dispute_Raised DEFAULT CAST(GETDATE() AS DATE),
    ResolvedDate    DATE               NULL,
    Resolution      VARCHAR(1000)      NULL,
    CONSTRAINT PK_Dispute PRIMARY KEY (DisputeID),
    CONSTRAINT FK_Dispute_Assignment FOREIGN KEY (AssignmentID) REFERENCES dbo.Assignment (AssignmentID),
    CONSTRAINT FK_Dispute_User FOREIGN KEY (RaisedByUserID) REFERENCES dbo.PlatformUser (UserID),
    CONSTRAINT FK_Dispute_Admin FOREIGN KEY (AdminID) REFERENCES dbo.Admin (AdminID),
    CONSTRAINT CK_Dispute_Type CHECK (DisputeType IN ('Payment','Quality','Deadline','Communication','Other')),
    CONSTRAINT CK_Dispute_Status CHECK (Status IN ('Open','Under Review','Resolved','Closed')),
    CONSTRAINT CK_Dispute_Dates CHECK (ResolvedDate IS NULL OR ResolvedDate >= RaisedDate),
    CONSTRAINT CK_Dispute_Resolved CHECK (Status NOT IN ('Resolved','Closed') OR (ResolvedDate IS NOT NULL AND AdminID IS NOT NULL))
);
GO

CREATE NONCLUSTERED INDEX IX_Skill_Category        ON dbo.Skill (CategoryID);
CREATE NONCLUSTERED INDEX IX_AIService_Category    ON dbo.AIService (CategoryID);
CREATE NONCLUSTERED INDEX IX_FS_Skill              ON dbo.FreelancerSkill (SkillID);
CREATE NONCLUSTERED INDEX IX_FSv_Service           ON dbo.FreelancerService (ServiceID);
CREATE NONCLUSTERED INDEX IX_Project_Client        ON dbo.Project (ClientID);
CREATE NONCLUSTERED INDEX IX_Project_Status        ON dbo.Project (Status) INCLUDE (Title, Budget, Deadline);
CREATE NONCLUSTERED INDEX IX_PS_Skill              ON dbo.ProjectSkill (SkillID);
CREATE NONCLUSTERED INDEX IX_Proposal_Freelancer   ON dbo.Proposal (FreelancerID);
CREATE NONCLUSTERED INDEX IX_Payment_Assignment    ON dbo.Payment (AssignmentID) INCLUDE (Amount, Status);
CREATE NONCLUSTERED INDEX IX_Payment_Date          ON dbo.Payment (PaymentDate);
CREATE NONCLUSTERED INDEX IX_Review_Reviewee       ON dbo.Review (RevieweeUserID) INCLUDE (Rating);
CREATE NONCLUSTERED INDEX IX_Dispute_Assignment    ON dbo.Dispute (AssignmentID);
GO

