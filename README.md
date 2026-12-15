# 📎 Project Name: Student Pulse — Student Digital Habits

> **Digital Use. Real Impact.**
> Digital behaviour, academic performance and mental wellbeing across 500,000 student records from 50 countries.
> Digital Egypt Pioneers Initiative (DEPI) — Ministry of Communications and Information Technology | YTA

---

## 📌 Project Overview

Student Digital Habits is a data project about how students use digital technology, and what that use appears to cost them. It takes a survey-style dataset covering 50 countries, cleans and models it in SQL Server, explores it in Python, interrogates it with SQL business questions, and publishes the result as Tableau dashboards and a Power BI report.

Every claim in the project is attached to a column, a query or a chart, and the analysis says **association** where it means association — not causation.

**Data source:** [Student Social Media & Brain Rot Dataset](https://www.kaggle.com/datasets/nitikachandel95/student-social-media-impact-dataset) (Kaggle) — 48 columns, one row per student, `student_id` unique. The SQL model and the Tableau workbook describe a 500,000-student population; the Python notebook records a 340,383-row extract of the same population.

Four themes are measured throughout:

- **Digital behaviour** — hours online, social media hours, session frequency, short-video and entertainment share, late-night use, composite brain rot index.
- **Academic performance** — study hours per week, class attendance rate, attention span, productivity score, academic risk.
- **Mental wellbeing** — sleep hours, stress level, anxiety score, depression score, wellbeing index.
- **Digital risk and commerce** — cyberbullying exposure, adult content exposure, advertising exposure, impulse purchase score, monthly digital spending.

Three artefacts make up the deliverable: the **Python notebook** (profiling, quality checks, figures), the **SQL Server database** (staging → typed table → star schema → analysis queries), and the **Tableau workbook** (5 dashboards, 39 worksheets on a flattened extract of the model). The **Power BI report** carries the cleaning, the analysis and the same KPI set into a second reporting layer.

---

## 👥 Team Members

| Role | Name | GitHub Profile |
| :--- | :--- | :--- |
| **Team Leader** | Amir Mohamed Sabry | [AmirMo-11](https://github.com/AmirMo-11) |
| **Member** | Hamza Ahmed Amer | [@username](https://github.com/username) |
| **Member** | Hamza Hossam Ahmed | [@hamza1798](https://github.com/hamza1798) |
| **Member** | Hamza Mahmoud Yassin | [@username](https://github.com/username) |

---

## 🎓 Instructor

- **Instructor Name:** Amal Mahmoud

---

## ⚒️ Technologies Used

| Tool | Role in the project |
| :--- | :--- |
| **Python 3 / Jupyter Notebook** | Load the file, profile every column, run quality checks, compute correlations, produce the analysis figures |
| **pandas, NumPy** | Dataframe operations, descriptive statistics, quartile grouping, correlation matrices, IQR outlier counting |
| **Matplotlib, Seaborn** | Chart theme, histograms, bar panels, line trends, scatter and box plots |
| **SQL Server (T-SQL, SSMS)** | Typed staging table, cleaning, constraints, star schema, profiling and the analysis questions |
| **Tableau** | 25 calculated fields, 39 worksheets, 5 dashboards on a Hyper extract |
| **Power BI** | Data cleaning and analysis, and the KPI report that presents the project's indicators |
| **Excel / CSV** | Interchange between stages and the working copy of the cleaned file |

---

## 🎯 Project Objectives

Answer six SMART questions on one population, each tied to specific columns:

1. **Q1** — Is heavier social media use associated with lower academic engagement (study hours, attendance, attention span)?
2. **Q2** — How does late-night device use relate to sleep and wellbeing?
3. **Q3** — Does digital access differ by a country's development level and by urban or rural residence?
4. **Q4** — Is greater advertising exposure associated with higher digital spending?
5. **Q5** — Which student groups carry the highest digital risk exposure (cyberbullying, adult content)?
6. **Q6** — Can behaviour and outcome measures be reduced to a small set of indicators a decision-maker can track?

Alongside the questions, the project delivers a typed and constrained SQL Server model, a documented cleaning trail, an exploratory analysis that reports association rather than causation, and a dashboard layer that answers the questions without anyone opening the notebook.

---

## 📦 Project Scope

- **In-Scope:**
  - The 48-column Kaggle dataset, 50 countries, one row per student.
  - Data quality work: types, missing values, duplicates, outliers, consistency checks.
  - A SQL Server star schema: `FactStudentBehavior` plus seven dimensions and a country context table.
  - Four SQL business questions with their result sets.
  - Five Tableau dashboards built on a flattened export of the model, and a Power BI report on the same data.
  - Project documentation covering pipeline, model, EDA, SQL analysis, dashboards, insights and limitations.

- **Out-of-Scope:**
  - Causal claims. The data is observational and the analysis stays at association.
  - Primary data collection or a new dataset.
  - Real-time or streaming pipelines.
  - Individual-level prediction or student scoring.
  - Deployment as a production application.

---

## 📅 Project Plan (5 Weeks)

| Week | Phase | Key Deliverables / Tasks | Status |
| :---: | :--- | :--- | :---: |
| **Week 1** | Data Preparation | Requirement gathering, dataset selection, staging load, cleaning and typing | ✅ Done |
| **Week 2** | Exploratory Analysis | Python EDA, quality checks, figures, SQL star schema and analysis queries | ✅ Done |
| **Week 3** | Visual Dashboards | Tableau calculated fields, worksheets and the five dashboards, plus the Power BI KPI report | ✅ Done |
| **Week 4** | Documentation | Insights extraction, project documentation and README | ✅ Done |
| **Week 5** | Final Review | Infographic, final presentation prep and review | ⏳ Pending |

---

## 📂 Repository Structure

```
Graduation-Project/
├── README.md
├── Student_Digital_Habits_Documentation_Rev4.pdf        # Full project documentation (55 pages)
├── Final_Student_Digital_Habits_EDA_Final.ipynb         # Python exploratory analysis
├── Student_Digital_Habits_EDA_dashboard_style.ipynb     # Python analysis with dashboard styling
├── Student_Digital_Habits_Deck_38slides_amir_link.pptx  # Final presentation (38 slides)
├── 01_data_cleaning.sql                                 # Staging, cleaning and typing (T-SQL)
├── 02_star_schema_modeling.sql                           # Star schema: FactStudentBehavior + dimensions
├── 03_dataset_overview.sql                               # Profiling queries over the model
└── 04_analysis.sql                                       # Business-question analysis queries
```

---

## 🔗 Project Link

- **GitHub Repository:** https://github.com/AmirMo-11/Graduation-Project
- **Tableau Workbook (`FINAL.twbx`, 106.7 MB):** [Release asset](https://github.com/AmirMo-11/Graduation-Project/releases/download/v1.0/FINAL.twbx) - [Drive mirror](https://drive.google.com/file/d/1H9nrMr2VTIifTLuwsNQcvef5imcRwNZL/view)
- **Final Presentation (38 slides, PPTX):** [Student_Digital_Habits_Deck_38slides_amir_link.pptx](https://github.com/AmirMo-11/Graduation-Project/blob/main/Student_Digital_Habits_Deck_38slides_amir_link.pptx)
- **Google Drive Folder (all project files):** https://drive.google.com/drive/folders/1fONR07HVpu5t-Khm4dtGKMaGAhLAEqjK
- **Project Documentation (PDF):** [Student_Digital_Habits_Documentation_Rev4.pdf](https://github.com/AmirMo-11/Graduation-Project/blob/main/Student_Digital_Habits_Documentation_Rev4.pdf)
- **Power BI Report:** _to be added_
