# HSU — Student Retention Analysis

Early-warning student retention analytics: identifying students at risk of dropping out early enough for advisors to intervene, and presenting the risk picture to stakeholders in an interactive dashboard.

> Graduate consulting project completed as part of the M.S. in Information Systems at Saint Louis University (Team Infinite), 2025.

## Problem

Universities often learn that a student is struggling only after they have already withdrawn. Retention teams need an **early-warning view**: which students show risk signals — falling GPA, low credit completion, weak engagement — while there is still time to act, and how risk is distributed across programmes and semesters.

## Approach

1. **Problem discovery & scoping** — consulting-style engagement: problem definition, project charter, and a case study of the retention problem (see `docs/`).
2. **Data preparation** — enrolment and performance records for **10K+ students** cleaned and structured for analysis.
3. **Analysis (Python / Pandas)** — exploratory analysis of dropout-risk factors: GPA trajectory, credits attempted vs. completed, semester-by-semester persistence.
4. **SQL analysis queries** — reusable queries for at-risk flags, retention by programme/semester, and GPA-trend cohorts (see `sql/`).
5. **Dashboard (Tableau)** — retention risk visualised by programme and semester, presented to faculty stakeholders (see `dashboards/`).

## Key Findings

- **GPA trajectory matters more than a single GPA snapshot** — students whose GPA falls across consecutive semesters are far more likely to leave than students with a stable, similar GPA.
- **Credit completion ratio is an early signal** — attempting many credits but completing few shows up one to two semesters before withdrawal.
- **Risk concentrates in the first year** — the first two semesters carry the highest dropout share, so early-semester monitoring gives the best intervention window.
- Risk profiles differ by programme, which is why the dashboard breaks risk down by programme and semester rather than reporting one university-wide number.

## Tools

- **Python (Pandas, NumPy)** — data cleaning and exploratory analysis
- **SQL** — retention and at-risk analysis queries
- **Tableau** — stakeholder dashboard
- **Excel** — supporting analysis and reporting

## Repository Structure

| Path | Contents |
| --- | --- |
| `docs/` | Consulting artefacts: project charter, problem definition & scope, case study and problem discovery, team role matrix |
| `dashboards/` | Tableau dashboard PDF export and project board screenshots |
| `reports/` | Final report and project presentation |
| `sql/` | `retention_queries.sql` — commented analysis queries (at-risk flags, retention by programme/semester, GPA-trend cohorts) |
| `notebooks/` | `retention_analysis.ipynb` — worked analysis on a synthetic demo dataset (see data policy below) |
| `data/` | Data policy note (`data/README.md`); raw student data is **not** published |

## Data Policy

The analysis was performed on institutional student records, which are not published in this repository. The notebook runs on a small **synthetic** dataset generated inline, purely to demonstrate the method. See [`data/README.md`](data/README.md).

## Team Artefacts

This was a team consulting project (Team Infinite). The charter, role matrix, and project-board screenshots in `docs/` and `dashboards/` are the team's engagement artefacts, kept as part of the project record.

## Author

**Saikrishna Oruganti** — Data Analyst · M.S. Information Systems, Saint Louis University
[LinkedIn](https://www.linkedin.com/in/saikrishnaoruganti) · [Portfolio](https://saikrishna14513.github.io)
