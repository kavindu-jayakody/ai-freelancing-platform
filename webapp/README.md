# AI Projects and Services Freelancing Platform – Web App

PUSL2019 Information Management and Retrieval · Group 38

A Node.js (Express + EJS) web application for the `AIFreelanceDB` SQL Server database.
It uses the database's stored procedures, views, functions and triggers directly.

| Page | What it does | Database objects used |
|---|---|---|
| Dashboard | Totals, latest projects, top freelancers | `vw_FreelancerProjectSummary` |
| Projects | List, search and filter by status | `Project`, `ProjectSkill` |
| Post a project | New project with skills and requirements | `sp_RegisterProject` |
| Project detail | Proposals, assignment, progress, payments, reviews, disputes | all workflow tables |
| Accept proposal | Award a project to a freelancer | `sp_AcceptProposal` → Trigger 1 |
| Record payment | Advance / milestone / final payments | `sp_RecordPayment`, `fn_CalculatePlatformFee` → Trigger 2 |
| Write review | Client ↔ freelancer review | Trigger 3, `fn_UserAverageRating` |
| Complete / terminate | Close an assignment | Trigger 4 |
| Freelancers | Profiles and skill search | `sp_FindFreelancersBySkills`, `vw_FreelancerProjectSummary` |
| Clients | Client summaries | `vw_ClientProjectSummary` |
| Payments | Balances per project, recent payments | `vw_ProjectPaymentSummary` |
| Reports | Revenue by month and category, AI service demand | `sp_GetRevenueReport`, `vw_AIServiceReport` |
| Admin | Resolve disputes; manage skills and services; add freelancers and clients | `Dispute`, `Skill`, `AIService`, `PlatformUser` |

Database rules are shown to the user: for example, an overpayment or a review on an
unfinished assignment is blocked by a trigger and its error message appears on the page.

## Requirements

- Node.js 18 or newer (https://nodejs.org)
- SQL Server with the `AIFreelanceDB` database already created (run the files in `../sql` in order)

## Setup (about 10 minutes)

### 1. Allow the app to connect to SQL Server

1. **Turn on SQL logins:** in SSMS, right-click the server → **Properties** → **Security** →
   choose **SQL Server and Windows Authentication mode** → OK.
2. **Enable TCP/IP:** open **SQL Server Configuration Manager** →
   **SQL Server Network Configuration** → **Protocols for SQLEXPRESS2025** → right-click
   **TCP/IP** → **Enable**.
3. **Start SQL Server Browser:** in Configuration Manager → **SQL Server Services** →
   right-click **SQL Server Browser** → **Properties** → Start Mode **Automatic** → **Start**.
4. **Restart SQL Server:** right-click **SQL Server (SQLEXPRESS2025)** → **Restart**.

### 2. Create the app login

Open `sql/create_app_login.sql` in SSMS and press **F5**.

### 3. Configure the app

```bash
cd webapp
copy .env.example .env
```

Open `.env` and check the values. The defaults match the login script and the
`SQLEXPRESS2025` instance.

### 4. Install and run

```bash
npm install
npm start
```

Open **http://localhost:3000**.

## Troubleshooting

| Message | Fix |
|---|---|
| Database login failed | Step 1.1 (mixed mode) and restart SQL Server; check `DB_USER`/`DB_PASSWORD` |
| Cannot reach SQL Server | Steps 1.2–1.4; or set `DB_PORT` to the TCP port shown under TCP/IP → IP Addresses → IPAll and leave `DB_INSTANCE` empty |
| msnodesqlv8 install warning | Safe to ignore unless you use `DB_AUTH=windows` |

## Project structure

```
webapp/
├── app.js            Express setup and routes
├── db.js             SQL Server connection pool and error messages
├── routes/           one file per area (projects, workflow, freelancers, ...)
├── views/            EJS pages and shared header/footer
├── public/style.css  styling
└── sql/create_app_login.sql
```
