USE AIFreelanceDB;
GO
_256', 'Demo@12SET IDENTITY_INSERT dbo.PlatformUser ON;
INSERT INTO dbo.PlatformUser (UserID,Email,PasswordHash,Phone,City,Country,UserType,CreatedAt) VALUES
 (1,  'nimal.perera@mail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234501','Colombo','Sri Lanka','Freelancer','2026-03-02'),
 (2,  'ayesha.fernando@mail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234502','Kandy','Sri Lanka','Freelancer','2026-03-05'),
 (3,  'kasun.jayasinghe@mail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234503','Galle','Sri Lanka','Freelancer','2026-03-09'),
 (4,  'priya.raman@mail.in',HASHBYTES('SHA2_256','Demo@1234'),'+919812345604','Chennai','India','Freelancer','2026-03-12'),
 (5,  'daniel.brooks@mail.co.uk',HASHBYTES('SHA2_256','Demo@1234'),'+447700900505','Manchester','United Kingdom','Freelancer','2026-03-15'),
 (6,  'sanduni.w@mail.lk',HASHBYTES('SHA2_256', 'Demo@1234'),'+94771234506', 'Ratnapura','Sri Lanka','Freelancer', '2026-03-20'),
 (7,  'mohamed.rizwan@mail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234507', 'Kurunegala','Sri Lanka','Freelancer','2026-04-01'),
 (8,  'elena.schmidt@mail.de',HASHBYTES('SHA2_256','Demo@1234'),'+4915112345608','Berlin','Germany','Freelancer','2026-04-03'),
 (9,  'tharindu.silva@mail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234509', 'Negombo','Sri Lanka','Freelancer','2026-04-08'),
 (10, 'hiroshi.tanaka@mail.jp',HASHBYTES('SHA2_256','Demo@1234'),'+819012345610','Osaka','Japan','Freelancer','2026-04-10'),
 (11, 'it@ceylonretail.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94112345611', 'Colombo','Sri Lanka','Client','2026-04-15'),
 (12, 'research@lankahealthlabs.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94112345612','Colombo','Sri Lanka','Client','2026-04-18'),
 (13, 'dilshan.g@startup.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94771234513', 'Matara','Sri Lanka','Client', '2026-04-22'),
 (14, 'data@bluewavelogistics.sg',HASHBYTES('SHA2_256','Demo@1234'),'+6561234514','Singapore','Singapore','Client','2026-04-25'),
 (15, 'tech@greenleafagri.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94452234515','Ratnapura','Sri Lanka','Client','2026-05-02'),
 (16, 'analytics@finedgebank.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94112345616','Colombo','Sri Lanka', 'Client','2026-05-06'),
 (17, 'sarah.mitchell@mail.au',HASHBYTES('SHA234'),'+61412345617','Melbourne','Australia', 'Client','2026-05-10'),
 (18, 'digital@serendibhotels.lk',HASHBYTES('SHA2_256','Demo@1234'),'+94912345618','Bentota','Sri Lanka', 'Client','2026-05-14'),
 (19, 'admin@edusmart.lk',HASHBYTES('SHA2_256', 'Demo@1234'),'+94112345619','Kandy','Sri Lanka', 'Client', '2026-05-20'),
 (20, 'product@novamedia.co.uk',HASHBYTES('SHA2_256','Demo@1234'),'+442071234520','London','United Kingdom','Client','2026-05-25');
SET IDENTITY_INSERT dbo.PlatformUser OFF;
GO

INSERT INTO dbo.Freelancer (FreelancerID, FirstName, LastName, Headline, Bio, HourlyRate, ExperienceYears, PortfolioURL) VALUES
 (1,'Nimal','Perera','Machine Learning Engineer','Builds predictive models for retail and finance using Python and scikit-learn.', 35.00, 6, 'https://github.com/nimalp-ml'),
 (2,'Ayesha','Fernando','NLP and Conversational AI Specialist','Designs chatbots and text analytics pipelines, including Sinhala and Tamil text.', 40.00, 5, 'https://ayeshanlp.dev'),
 (3,'Kasun','Jayasinghe','Computer Vision Engineer','Object detection and medical imaging with PyTorch, OpenCV and YOLO.',38.00, 7, 'https://kasuncv.io'),
 (4,'Priya','Raman','Data Analyst and BI Developer','Power BI dashboards, SQL data warehousing and statistical analysis.',25.00, 4, 'https://priyaraman.in'),
 (5,'Daniel','Brooks','Generative AI and LLM Developer','RAG systems, LLM fine-tuning and prompt engineering for production apps.',60.00, 8, 'https://danielbrooks.ai'),
 (6,'Sanduni','Wickramasinghe','Deep Learning Researcher','Deep neural networks, model optimisation and responsible AI evaluation.',45.00, 5, 'https://sanduni-dl.github.io'),
 (7,'Mohamed','Rizwan','MLOps Engineer','Containerised model deployment, CI/CD for ML and cloud monitoring.',42.00, 6, 'https://rizwan-mlops.dev'),
 (8,'Elena','Schmidt','Speech and Audio AI Engineer','Speech recognition, transcription and audio classification systems.',50.00, 9, 'https://elenaschmidt.de'),
 (9,'Tharindu','Silva','Junior Data Analyst','Data cleaning, exploratory analysis and KPI dashboards.',22.00, 2, NULL),
 (10,'Hiroshi','Tanaka','Reinforcement Learning Specialist','Reinforcement learning for robotics, games and route optimisation.',55.00, 10,'https://tanaka-rl.jp');
GO

INSERT INTO dbo.Client (ClientID, ClientName, ClientType, Industry, Website, CompanyRegNo) VALUES
 (11,'Ceylon Retail Group','Organization','Retail','https://ceylonretail.lk','PV00012345'),
 (12,'Lanka Health Labs','Organization','Healthcare','https://lankahealthlabs.lk','PV00023456'),
 (13,'Dilshan Gunawardena','Individual','Technology Startup', NULL, NULL),
 (14,'BlueWave Logistics','Organization','Logistics','https://bluewavelogistics.sg','201912345K'),
 (15,'GreenLeaf Agritech','Organization','Agriculture','https://greenleafagri.lk','PV00034567'),
 (16,'FinEdge Bank','Organization','Finance','https://finedgebank.lk','PB00045678'),
 (17,'Sarah Mitchell','Individual','Education',   NULL,NULL),
 (18,'Serendib Hotels','Organization','Hospitality','https://serendibhotels.lk','PV00056789'),
 (19,'EduSmart Academy','Organization','Education','https://edusmart.lk','PV00067890'),
 (20,'Nova Media','Organization','Media','https://novamedia.co.uk','12345678');
GO

SET IDENTITY_INSERT dbo.Admin ON;
INSERT INTO dbo.Admin (AdminID, FullName, Email, Phone, AdminRole) VALUES
 (1,'Ruwan Bandara','ruwan.b@aifreelance.lk','+94770000001','Super Admin'),
 (2,'Chamari Dissanayake','chamari.d@aifreelance.lk','+94770000002','Account Manager'),
 (3,'Asanka Herath','asanka.h@aifreelance.lk','+94770000003','Finance Officer'),
 (4,'Nadeesha Kumari','nadeesha.k@aifreelance.lk','+94770000004','Support Agent'),
 (5,'Imran Farook','imran.f@aifreelance.lk','+94770000005','Support Agent'),
 (6,'Shehani Rodrigo','shehani.r@aifreelance.lk','+94770000006','Platform Manager'),
 (7,'Lahiru Madushanka','lahiru.m@aifreelance.lk','+94770000007','Account Manager'),
 (8,'Dinithi Senanayake','dinithi.s@aifreelance.lk','+94770000008','Finance Officer'),
 (9,'Kavindu Abeysekara','kavindu.a@aifreelance.lk','+94770000009','Support Agent'),
 (10,'Malsha Peiris','malsha.p@aifreelance.lk','+94770000010','Platform Manager');
SET IDENTITY_INSERT dbo.Admin OFF;
GO

SET IDENTITY_INSERT dbo.AICategory ON;
INSERT INTO dbo.AICategory (CategoryID, CategoryName, Description) VALUES
 (1,  'Machine Learning','Supervised and unsupervised learning for prediction and classification.'),
 (2,  'Deep Learning', 'Neural network models such as CNNs, RNNs and transformers.'),
 (3,  'Natural Language Processing','Understanding and generating human language: chatbots, sentiment, translation.'),
 (4,  'Computer Vision','Image and video understanding: detection, segmentation, recognition.'),
 (5,  'Generative AI','LLMs, retrieval-augmented generation, image and content generation.'),
 (6,  'Data Analytics','Data preparation, statistics, business intelligence and dashboards.'),
 (7,  'MLOps','Deploying, monitoring and maintaining machine learning models in production.'),
 (8,  'Speech and Audio AI','Speech recognition, text-to-speech and audio classification.'),
 (9,  'Reinforcement Learning','Agents that learn by reward: robotics, optimisation, games.'),
 (10, 'AI Ethics and Governance','Bias auditing, explainability and regulatory compliance of AI systems.');
SET IDENTITY_INSERT dbo.AICategory OFF;
GO

SET IDENTITY_INSERT dbo.Skill ON;
INSERT INTO dbo.Skill (SkillID, SkillName, CategoryID, Description) VALUES
 (1,'Scikit-learn',1,'Classical ML algorithms in Python.'),
 (2,'TensorFlow',2,'Deep learning framework by Google.'),
 (3,'PyTorch',2,'Deep learning framework by Meta.'),
 (4,'Hugging Face Transformers',3,'Pre-trained transformer models for NLP.'),
 (5,'OpenCV',4,'Image processing and classical computer vision.'),
 (6,'YOLO Object Detection',4,'Real-time object detection models.'),
 (7,'LLM Fine-tuning',5,'Adapting large language models to a domain.'),
 (8,'Prompt Engineering and RAG', 5,'Prompt design and retrieval-augmented generation.'),
 (9,'Power BI',6,'Microsoft business intelligence dashboards.'),
 (10,'SQL and Data Warehousing',6,'Relational querying and warehouse design.'),
 (11,'Docker and Kubernetes for ML',7,'Containerised deployment of ML services.'),
 (12,'Speech Recognition',8,'Automatic speech recognition (ASR) systems.'),
 (13,'Stable-Baselines3',9,'Reinforcement learning algorithm library.'),
 (14,'Responsible AI Auditing',10,'Fairness, bias and explainability assessment.');
SET IDENTITY_INSERT dbo.Skill OFF;
GO

SET IDENTITY_INSERT dbo.AIService ON;
INSERT INTO dbo.AIService (ServiceID, ServiceName, CategoryID, Description) VALUES
 (1,'Predictive Model Development',1,'End-to-end predictive models from data preparation to evaluation.'),
 (2,'Deep Learning Model Training',2,'Design and training of custom neural networks.'),
 (3,'Chatbot and Conversational AI',3,'Customer-support and FAQ chatbots.'),
 (4,'Sentiment and Text Analytics',3,'Sentiment, topic and entity analysis of text.'),
 (5,'Image Recognition System',4,'Image classification and object detection solutions.'),
 (6,'Generative AI and RAG Apps',5,'LLM-powered assistants grounded on company documents.'),
 (7,'BI Dashboard and Data Analysis',6,'Interactive dashboards and analytical reports.'),
 (8,'ML Model Deployment (MLOps)',7,'Packaging, deploying and monitoring models in the cloud.'),
 (9,'Speech-to-Text Solution',8,'Transcription and voice interfaces.'),
 (10,'AI Model Audit and Bias Review',10,'Independent fairness and compliance review of AI models.');
SET IDENTITY_INSERT dbo.AIService OFF;
GO

INSERT INTO dbo.FreelancerSkill (FreelancerID, SkillID, ProficiencyLevel, YearsOfExperience) VALUES
 (1, 1,'Expert',6),(1,10,'Advanced',5),(1, 11,'Intermediate',2),
 (2, 4,'Expert',5),(2,8,'Advanced',2),(2, 14,'Intermediate',1),
 (3, 3,'Advanced',5),(3,5,'Expert',7),(3, 6,'Expert',4),
 (4, 9,'Expert',4),(4,10,'Advanced',4),(4, 1,'Intermediate',2),
 (5, 7,'Expert',3),(5,8,'Expert',3),(5, 4,'Advanced',4),
 (6, 2,'Expert',5),(6,3,'Advanced',4),(6, 14,'Advanced',3),
 (7, 11,'Expert',6),(7,1,'Advanced',4),
 (8, 12,'Expert',9),(8,3,'Advanced',5),
 (9, 9,'Intermediate',2),(9,10,'Intermediate',2),
 (10,13,'Expert',8),(10,3,'Advanced',6);
GO

INSERT INTO dbo.FreelancerService (FreelancerID, ServiceID, PricingModel, Rate, DeliveryDays) VALUES
 (1,1,'Fixed',2000.00,30),(1,8,'Hourly',35.00,10),
 (2,3,'Fixed',1500.00,21),(2, 4,'Fixed',1200.00,14),
 (3,5,'Fixed',3000.00,35),
 (4,7,'Fixed',1000.00,14),
 (5,6,'Fixed',2500.00,25),(5,3,'Hourly',60.00, 20),
 (6,2,'Fixed',4000.00,40),(6,10,'Fixed',2500.00, 20),
 (7,8,'Hourly',42.00,10),
 (8,9,'Fixed',1800.00,25),
 (9,7,'Hourly',22.00,15),
 (10,2,'Hourly',55.00,30);
GO
SET IDENTITY_INSERT dbo.Project ON;
INSERT INTO dbo.Project (ProjectID,ClientID,ServiceID,Title,Description,Budget,ExperienceLevel,PostedDate,Deadline) VALUES
 (1,11,1,'Customer churn prediction model','Predict which loyalty-card customers are likely to stop shopping within 90 days.',2500.00,'Intermediate','2026-06-01', '2026-08-15'),
 (2,12,5,'Chest X-ray anomaly detection','Deep learning model that flags abnormal chest X-rays for radiologist review.',6000.00,'Expert','2026-06-05','2026-09-30'),
 (3,13,3,'Sinhala-English support chatbot','Bilingual chatbot answering customer FAQs on a startup website.', 1800.00, 'Intermediate','2026-06-10','2026-08-01'),
 (4,14,7,'Delivery KPI dashboard','Power BI dashboard tracking on-time delivery, fleet usage and fuel cost.',1200.00, 'Entry','2026-06-15','2026-07-31'),
 (5,15,5,'Tea leaf disease detection','Mobile-friendly model that detects blister blight and other diseases from leaf photos.',       3500.00, 'Intermediate', '2026-06-20', '2026-09-15'),
 (6,16,1,'Card fraud detection model','Real-time scoring model for suspicious card transactions.',5000.00,'Expert','2026-07-01','2026-12-20'),
 (7,17,6,'AI tutor using course notes (RAG)','Study assistant that answers questions grounded on uploaded lecture notes.',2200.00, 'Intermediate','2026-07-05','2026-09-05'),
 (8,18,4,'Hotel review sentiment analysis','Classify guest reviews from booking sites by sentiment and topic.',1500.00, 'Entry','2026-08-01','2026-12-15'),
 (9,19,9,'Lecture transcription service','Automatic transcription of recorded lectures with speaker labels.',2000.00, 'Intermediate', '2026-08-10', '2026-12-31'),
 (10,20,6,'Generative AI content assistant','Internal assistant that drafts article outlines in the newsroom style guide.',4000.00,'Expert','2026-09-01','2027-01-31'),
 (11,11,8,'Deploy recommendation model to cloud','Containerise an existing recommender and deploy it with monitoring.',1600.00,'Intermediate','2026-11-10', '2027-01-15'),
 (12,16,10,'Bias audit of loan approval model','Independent fairness review of the bank''s loan approval model.',3000.00, 'Expert','2026-11-20','2027-02-28');
SET IDENTITY_INSERT dbo.Project OFF;
GO

INSERT INTO dbo.ProjectSkill (ProjectID, SkillID, RequiredLevel) VALUES
 (1,1,'Advanced'), (1,10,'Intermediate'),
 (2, 3, 'Advanced'),(2, 5,'Advanced'),
 (3, 4, 'Advanced'),(3, 8,'Intermediate'),
 (4, 9, 'Intermediate'),(4,10,'Beginner'),
 (5, 6, 'Advanced'),(5, 5,'Intermediate'),
 (6, 1, 'Expert'),(6, 11,'Intermediate'),
 (7, 8, 'Advanced'),(7, 7, 'Intermediate'),
 (8, 4, 'Intermediate'),
 (9, 12, 'Advanced'),
 (10, 7, 'Expert'),(10,8, 'Advanced'),
 (11, 11, 'Advanced'),
 (12, 14, 'Expert');
GO

INSERT INTO dbo.ProjectRequirement (ProjectID, RequirementNo, RequirementText, Priority) VALUES
 (1,1,'Model must reach at least 80% recall on churned customers.','Must Have'),
 (1,2,'Provide feature importance explanation for marketing team.','Should Have'),
 (2,1,'Patient data must be anonymised before training.','Must Have'),
 (2,2,'Sensitivity of at least 90% on the validation set.','Must Have'),
 (3,1,'Support both Sinhala and English input.','Must Have'),
 (3,2,'Hand over to a human agent when confidence is low.','Should Have'),
 (4,1,'Dashboard refreshes daily from the SQL warehouse.','Must Have'),
 (5,1,'Model must run offline on a mid-range Android phone.','Must Have'),
 (5,2,'Detect at least four common tea leaf diseases.','Must Have'),
 (6,1,'Score a transaction in under 200 ms.','Must Have'),
 (6,2,'Comply with the bank''s data retention policy.','Must Have'),
 (7,1,'Answers must cite the source page of the notes.','Must Have'),
 (8,1,'Classify reviews into at least five topics.','Should Have'),
 (9,1,'Word error rate below 15% for lecture audio.','Must Have'),
 (10,1,'No customer data may leave the company cloud tenancy.','Must Have'),
 (11,1,'Deployment must include health checks and alerting.','Must Have'),
 (12,1,'Report disparate impact across gender and age groups.','Must Have');
GO

SET IDENTITY_INSERT dbo.Proposal ON;
INSERT INTO dbo.Proposal (ProposalID, ProjectID, FreelancerID, CoverLetter, BidAmount, EstimatedDays, SubmittedDate, Status) VALUES
 (1,1,1,'I have built churn models for two supermarket chains using gradient boosting.',2300.00, 30,'2026-06-03','Pending'),
 (2,1,4,'I can deliver a logistic regression model with a Power BI summary.',2000.00, 25,'2026-06-04','Pending'),
 (3,2,3,'Experienced in medical imaging with PyTorch and Grad-CAM explanations.',5800.00, 45,'2026-06-07','Pending'),
 (4,2,6,'I propose a DenseNet-based classifier with careful validation.',5500.00, 50,'2026-06-08','Pending'),
 (5,3,2,'I have shipped Sinhala NLP chatbots for two local companies.',1700.00, 20,'2026-06-12','Pending'),
 (6,4,9,'I will build the dashboard with daily refresh and drill-down by route.',1100.00, 14,'2026-06-16', 'Pending'),
 (7,4,4,'Power BI expert, can add forecasting visuals.',1150.00, 15, '2026-06-17','Pending'),
 (8,5,3,'YOLO-based detector optimised for mobile with TensorFlow Lite export.',3300.00, 35,'2026-06-22', 'Pending'),
 (9,6,1,'I will build an XGBoost fraud model with streaming feature pipeline.',4800.00, 40,'2026-07-03', 'Pending'),
 (10,6,7,'I can build and deploy the fraud model with full monitoring.',4900.00, 38,'2026-07-04', 'Pending'),
 (11,7,5,'RAG assistant with citation support using a vector database.',2100.00, 21,'2026-07-07', 'Pending'),
 (12,8,2,'Transformer-based sentiment and topic classifier for hotel reviews.',1400.00, 18,'2026-08-03', 'Pending'),
 (13,9,8,'Whisper-based transcription pipeline with speaker diarisation.',1900.00, 25,'2026-08-12', 'Pending'),
 (14,10,5,'Fine-tuned LLM assistant following your style guide.',3900.00, 30,'2026-09-03', 'Pending'),
 (15,10,6,'I can fine-tune an open model and evaluate it for bias.',3700.00, 35,'2026-09-04', 'Pending'),
 (16,11,7,'I deploy ML services on Kubernetes with Prometheus monitoring.',1500.00, 10,'2026-11-12', 'Pending'),
 (17,12,6,'I have audited credit models using fairness metrics and SHAP.',2800.00, 20,'2026-11-22', 'Pending'),
 (18,11,1,'I can containerise the model and set up CI/CD.',1550.00, 12, '2026-11-13','Shortlisted'),
 (19,3,5,'LLM-based chatbot with retrieval over your FAQ pages.',1750.00, 18, '2026-06-13','Pending'),
 (20,8,9,'I can label the reviews and build a simple classifier.',1200.00, 20, '2026-08-04','Withdrawn');

SET IDENTITY_INSERT dbo.Proposal OFF;
GOSET IDENTITY_INSERT dbo.Assignment ON;
INSERT INTO dbo.Assignment (AssignmentID,ProposalID,AgreedAmount,StartDate,DueDate,ProgressPercent) VALUES
 (1,1,2300.00,'2026-06-08','2026-07-08',10),
 (2,3,5800.00,'2026-06-12','2026-07-27',10),
 (3,5,1700.00,'2026-06-15','2026-07-05',10),
 (4,6,1100.00,'2026-06-20','2026-07-04',10),
 (5,8,3300.00,'2026-06-25','2026-07-30',10),
 (6,9,4800.00,'2026-07-08','2026-12-15',70),
 (7,11,2100.00,'2026-07-10','2026-07-31',10),
 (8,12,1400.00,'2026-08-08','2026-12-10',60),
 (9,13,1900.00,'2026-08-15','2026-12-20',45),
 (10,14,3900.00,'2026-09-08','2027-01-20',25);
SET IDENTITY_INSERT dbo.Assignment OFF;
GO

UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-06' WHERE AssignmentID=1;
UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-25' WHERE AssignmentID=2;
UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-04' WHERE AssignmentID=3;
UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-03' WHERE AssignmentID=4;
UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-29' WHERE AssignmentID=5;
UPDATE dbo.Assignment SET Status='Completed',CompletedDate='2026-07-30' WHERE AssignmentID=7;
GO


SET IDENTITY_INSERT dbo.Review ON;
INSERT INTO dbo.Review (ReviewID,AssignmentID,ReviewerUserID,RevieweeUserID,Rating,Comment,ReviewDate) VALUES
(1,1,11,1,5,'Accurate churn model delivered ahead of schedule.','2026-07-08'),
(2,1,1,11,4,'Clear requirements; data access took a few days.','2026-07-08'),
(3,2,12,3,5,'Excellent model and very good documentation for clinicians.','2026-07-27'),
(4,2,3,12,5,'Professional team and well-prepared datasets.','2026-07-27'),
(5,3,13,2,4,'Chatbot works well; Sinhala handling needed minor fixes.','2026-07-06'),
(6,3,2,13,5,'Responsive client and quick feedback.','2026-07-06'),
(7,4,14,9,4,'Good dashboard for a junior analyst, a little slow on changes.','2026-07-05'),
(8,4,9,14,3,'Requirements changed twice during the project.','2026-07-05'),
(9,5,15,3,5,'The disease detector works offline exactly as requested.','2026-07-31'),
(10,5,3,15,4,'Good collaboration; field images arrived late.','2026-07-31'),
(11,7,17,5,5,'The AI tutor cites sources perfectly. Highly recommended.','2026-08-01'),
(12,7,5,17,5,'Great client, clear goals and prompt payment.','2026-08-01');
SET IDENTITY_INSERT dbo.Review OFF;
GO


SET IDENTITY_INSERT dbo.Dispute ON;
INSERT INTO dbo.Dispute (DisputeID,AssignmentID,RaisedByUserID,AdminID,DisputeType,Description,Status,RaisedDate,ResolvedDate,Resolution) VALUES
(1,1,1,4,'Communication','Client did not provide database access for five days.','Resolved','2026-06-12','2026-06-14','Admin contacted client; access granted and deadline unchanged.'),
(2,2,12,5,'Deadline','First model version delivered two days late.','Closed','2026-07-01','2026-07-02','Delay accepted by client after explanation.'),
(3,3,13,4,'Quality','Chatbot misread some Sinhala Unicode input.','Resolved','2026-06-30','2026-07-03','Freelancer fixed tokenisation at no extra cost.'),
(4,4,9,2,'Other','Client changed dashboard scope twice.','Resolved','2026-06-28','2026-07-01','Scope frozen; extra visual moved to a future project.'),
(5,5,15,9,'Communication','Freelancer unreachable over a weekend.','Closed','2026-07-12','2026-07-13','Freelancer had informed in advance; no action needed.'),
(6,6,16,3,'Payment','Milestone invoice amount questioned by client finance team.','Resolved','2026-10-10','2026-10-14','Milestone value confirmed against proposal; paid 15 Oct.'),
(7,7,5,NULL,'Other','Request to publish project as portfolio case study.','Open','2026-08-05',NULL,NULL),
(8,8,2,8,'Payment','Advance payment still pending in wallet.','Under Review','2026-08-20',NULL,NULL),
(9,9,19,5,'Quality','Speaker labels incorrect in two recordings.','Under Review','2026-11-25',NULL,NULL),
(10,10,20,3,'Payment','Card payment for advance failed; client requests alternative.','Resolved','2026-09-10','2026-09-12','Client advised to pay by bank transfer; card provider issue.');
SET IDENTITY_INSERT dbo.Dispute OFF;
GO
