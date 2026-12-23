# Hospital Readmission Analysis: Diabetes 130-US Hospitals

**Which patient groups have the highest 30-day readmission percentages, and who should be prioritised for follow-up after discharge?**

An exploratory analysis of diabetic patient encounters using **PostgreSQL** and **Power BI**.

## Highlights

| Total encounters | Unique patients | Readmitted within 30 days | 30-day readmission % |
|---|---|---|---|
| 101,766 | 71,518 | 11,357 | **11.16%** |

- **Prior inpatient visits:** 37.44% for the 6–10 group, and 58.65% for 11+ (a small group).
- **Prior emergency visits:** 24.94% with 3 or more visits, against 10.47% with none.
- **Insulin:** 13.90% where the dose went down and 12.99% where it went up.

## Business Problem

Hospitals have limited follow-up resources. Knowing which patient groups return more often helps them plan discharges and decide where closer monitoring may be worthwhile.

## Dataset

[Diabetes 130-US Hospitals for Years 1999–2008](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008), UCI Machine Learning Repository.

It covers demographics, diagnoses, medications, admission and discharge details, and a readmission label: `<30`, `>30` or `NO`.

## Tools

| Tool | Used for |
|---|---|
| PostgreSQL | Exploration, cleaning and analysis |
| Power BI and DAX | Dashboard, KPIs and measures |
| Excel | Initial data inspection |

## Data Preparation

- Converted `?` placeholders to `NULL` and measured missing values in key columns.
- Reviewed repeat patients using `patient_nbr` and built a separate first-encounter table for patient-level exploration.
- Reviewed the admission type, admission source and discharge disposition lookup tables.
- Created age midpoints for age-based analysis.

The dashboard uses **all encounters**, because repeat visits carry information about hospital use.

**SQL techniques:** joins, CTEs, `CASE`, conditional aggregation, subqueries and window functions.

## Dashboard

**Page 1, Readmission Overview:** KPI cards, readmission distribution, and breakdowns by age, gender, race, admission type and admission source. Filters for gender, age group, admission type and medical specialty.

<img width="1200" height="680" alt="Screenshot 2026-12-23 154158" src="https://github.com/user-attachments/assets/c67e62e5-64ce-4824-94e6-930c496cdeba" />


**Page 2, Utilisation and Clinical Analysis:** prior emergency and inpatient visits, A1C result, insulin change, and age by gender.

<img width="1207" height="676" alt="Screenshot 2026-12-23 154215" src="https://github.com/user-attachments/assets/4108db14-4a2e-43d1-9643-3920eb802d55" />


## Key Findings

| Area | Observation |
|---|---|
| Utilisation | Readmission % is markedly higher among encounters with more prior emergency or inpatient visits. |
| Age | 20–30 is highest across all encounters (14.24%). |
| Diagnoses | Encounters with 10+ diagnoses show 12.33%. |
| A1C | Encounters with no recorded result are highest (11.42%). |
| Admission type | Emergency 11.52%, elective 10.39%. |

**A note on age:** with one encounter per patient, and deaths and hospice discharges removed, the 20–30 figure falls to 7.40% and ages 80–90 are highest (10.76%). The 20–30 result therefore depends on how encounters are counted and should not be read as a patient-level risk.

## Recommendations

1. Assess patients with repeated emergency or inpatient visits for additional follow-up.
2. Give patients with many recorded diagnoses more thorough discharge planning.
3. Review cases involving insulin dose changes.
4. Investigate missing A1C results.
5. Track these patterns over time.

These are exploratory and need review by healthcare professionals before any clinical use.

## Limitations

- Repeat encounters mean frequent visitors can strongly influence the percentages.
- The all-encounter figures include discharges due to death or to hospice.
- There are no admission dates, so the 30-day labels cannot be verified independently.
- 11.16% is the share of all encounters labelled `<30`, not a formal hospital readmission rate.
- Some fields have missing values, and small groups give unstable percentages.
- The data is from 1999–2008. The results show associations, not causes, and are not a validated risk model.

## Author

**Syed Auliya Mohiddin**, aspiring Data Analyst
[GitHub](https://github.com/Syed-Auliya)
