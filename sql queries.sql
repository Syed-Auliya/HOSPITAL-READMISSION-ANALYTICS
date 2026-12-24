CREATE DATABASE hospital_readmission;


CREATE TABLE diabetic_patients (
    encounter_id BIGINT PRIMARY KEY,
    patient_nbr BIGINT,
    race VARCHAR(30),
    gender VARCHAR(15),
    age VARCHAR(15),
    weight VARCHAR(20),
    admission_type_id INTEGER,
    discharge_disposition_id INTEGER,
    admission_source_id INTEGER,
    time_in_hospital INTEGER,
    payer_code VARCHAR(20),
    medical_specialty VARCHAR(100),

    num_lab_procedures INTEGER,
    num_procedures INTEGER,
    num_medications INTEGER,

    number_outpatient INTEGER,
    number_emergency INTEGER,
    number_inpatient INTEGER,

    diag_1 VARCHAR(20),
    diag_2 VARCHAR(20),
    diag_3 VARCHAR(20),
    number_diagnoses INTEGER,

    max_glu_serum VARCHAR(20),
    A1Cresult VARCHAR(20),

    metformin VARCHAR(20),
    repaglinide VARCHAR(20),
    nateglinide VARCHAR(20),
    chlorpropamide VARCHAR(20),
    glimepiride VARCHAR(20),
    acetohexamide VARCHAR(20),
    glipizide VARCHAR(20),
    glyburide VARCHAR(20),
    tolbutamide VARCHAR(20),
    pioglitazone VARCHAR(20),
    rosiglitazone VARCHAR(20),
    acarbose VARCHAR(20),
    miglitol VARCHAR(20),
    troglitazone VARCHAR(20),
    tolazamide VARCHAR(20),
    examide VARCHAR(20),
    citoglipton VARCHAR(20),
    insulin VARCHAR(20),

    glyburide_metformin VARCHAR(20),
    glipizide_metformin VARCHAR(20),
    glimepiride_pioglitazone VARCHAR(20),
    metformin_rosiglitazone VARCHAR(20),
    metformin_pioglitazone VARCHAR(20),
    change VARCHAR(10),
    diabetesMed VARCHAR(10),
    readmitted VARCHAR(10)
);

CREATE TABLE admission_type (
    admission_type_id INT PRIMARY KEY,
    description VARCHAR(100)
);

CREATE TABLE discharge_disposition (
    discharge_disposition_id INTEGER PRIMARY KEY,
    description VARCHAR(200)
);

CREATE TABLE admission_source (
    admission_source_id INTEGER PRIMARY KEY,
    description VARCHAR(150)
);

SELECT COUNT(*) FROM diabetic_patients;

SELECT * FROM diabetic_patients
LIMIT 10;

-- STEP 1

UPDATE diabetic_patients
SET weight= NULLIF(weight,'?'),
    race=NULLIF(race,'?'),
	payer_code=NULLIF(payer_code,'?'),
	medical_specialty=NULLIF(medical_specialty,'?'),
	diag_1=NULLIF(diag_1,'?'),
	diag_2=NULLIF(diag_2,'?'),
	diag_3=NULLIF(diag_3,'?');

SELECT ROUND(COUNT(*) FILTER(WHERE weight IS NULL) *100.0 /COUNT(*),2) AS weight_null_per,
	   ROUND(COUNT(*) FILTER(WHERE race IS NULL) *100.0 /COUNT(*),2) AS race_null_per,
	   ROUND(COUNT(*) FILTER(WHERE payer_code IS NULL) *100.0 /COUNT(*),2) AS payer_code_null_per,
	   ROUND(COUNT(*) FILTER(WHERE medical_specialty IS NULL) *100.0 /COUNT(*),2) AS medical_specialty_null_per,
	   ROUND(COUNT(*) FILTER(WHERE diag_1 IS NULL) *100.0 /COUNT(*),2) AS diag_1_null_per,
	   ROUND(COUNT(*) FILTER(WHERE diag_2 IS NULL) *100.0 /COUNT(*),2) AS diag_2_null_per,
	   ROUND(COUNT(*) FILTER(WHERE diag_3 IS NULL) *100.0 /COUNT(*),2) AS diag_3_null_per
FROM diabetic_patients;

--STEP 2

SELECT patient_nbr,COUNT(*)encounter_count
FROM diabetic_patients
GROUP BY patient_nbr
HAVING COUNT(*) >1
ORDER BY encounter_count DESC
LIMIT 10;
"patient_nbr"	"encounter_count"
88785891	40
43140906	28
1660293	23
88227540	23
23199021	23
23643405	22
84428613	22
92709351	21
29903877	20
37096866	20

-- Deduplication

CREATE TABLE diabetic_data_dedup AS
SELECT t.*
FROM diabetic_patients AS t
INNER JOIN (
    SELECT
        patient_nbr,
        MIN(encounter_id) AS first_encounter
    FROM diabetic_patients
    GROUP BY patient_nbr
) first_enc
ON t.patient_nbr = first_enc.patient_nbr
AND t.encounter_id = first_enc.first_encounter;


select count(*) from diabetic_data_dedup;
71518

-- STEP 3
SELECT discharge_disposition_id,COUNT(*) AS encoun_cnt
FROM diabetic_patients
GROUP BY discharge_disposition_id
ORDER BY encoun_cnt DESC;

SELECT * FROM discharge_disposition
WHERE description ilike '%hospice%' OR description ilike '%expired%' OR description ilike'deceased';
--11,13,14,19,20,21

DELETE FROM diabetic_data_dedup
WHERE discharge_disposition_id IN(11,13,14,19,20,21);

--STEP 5
ALTER TABLE diabetic_data_dedup
ADD COLUMN age_midpoint INT;

UPDATE diabetic_data_dedup
SET age_midpoint=CASE 
		WHEN age='[0-10)' THEN 5
		WHEN age='[10-20)' THEN 15
		WHEN age='[20-30)' THEN 25
		WHEN age='[30-40)' THEN 35
		WHEN age='[40-50)' THEN 45
		WHEN age='[50-60)' THEN 55
		WHEN age='[60-70)' THEN 65
		WHEN age='[70-80)' THEN 75
		WHEN age='[80-90)' THEN 85
		WHEN age='[90-100)' THEN 95
		ELSE 105
END;

--EXPLORATORY ANALYSIS
SELECT readmitted,COUNT(*)AS encounter_count,
		ROUND(COUNT(*)* 100.0 /(SELECT COUNT(*) FROM diabetic_data_dedup),1)AS pct_of_total
FROM diabetic_data_dedup
GROUP BY readmitted
ORDER BY encounter_count DESC;

"readmitted"	"encounter_count"	"pct_of_total"
"NO"	41474	59.3
">30"	22222	31.8
"<30"	6277	9.0

SELECT age,age_midpoint,
		COUNT(*)as total_encounters,
		ROUND(SUM((readmitted='<30')::INTEGER)*100.0/COUNT(*),2) AS readmitted_under30
FROM diabetic_data_dedup
GROUP BY age,age_midpoint
ORDER BY age_midpoint;

"age"	"age_midpoint"	"total_encounters"	"readmitted_under30"
"[0-10)"	5	153	1.96
"[10-20)"	15	534	4.87
"[20-30)"	25	1121	7.40
"[30-40)"	35	2692	6.98
"[40-50)"	45	6828	7.41
"[50-60)"	55	12349	7.12
"[60-70)"	65	15684	9.00
"[70-80)"	75	17750	10.24
"[80-90)"	85	11102	10.76
"[90-100)"	95	1760	9.55

SELECT a.description,
		COUNT(*)as total_encounters,
		ROUND(SUM((d.readmitted='<30')::INTEGER)*100.0/COUNT(*),2) AS readmission_rate_pct
FROM diabetic_data_dedup d
JOIN admission_type a
ON d.admission_type_id=a.admission_type_id
GROUP BY a.description
ORDER BY readmission_rate_pct DESC;

"description"	"total_encounters"	"readmission_rate_pct"
"Newborn"	9	11.11
"NULL"	4516	9.96
"Emergency"	35466	9.17
"Urgent"	12802	8.97
"Not Available"	3086	8.55
"Elective"	13785	8.28
"Not Mapped"	291	7.22
"Trauma Center"	18	0.00

--Advanced
WITH patient_risk AS(
SELECT encounter_id,
		patient_nbr,
		age_midpoint,
		time_in_hospital,
		num_medications,
		num_lab_procedures,
		number_diagnoses,
		number_inpatient,
		number_emergency,
		number_outpatient,
		diag_1,
		CASE WHEN readmitted='<30' THEN 1 ELSE 0 END AS is_readmitted_30
		FROM diabetic_data_dedup
)
SELECT * FROM patient_risk;


WITH patient_risk_base AS(
	SELECT encounter_id,
			age_midpoint,
			num_medications,
			readmitted,
			CASE WHEN readmitted='<30' THEN 1 ELSE 0 END AS is_readmitted
	FROM diabetic_data_dedup
)
SELECT encounter_id,
			age_midpoint,
			num_medications,
		RANK()OVER(PARTITION BY age_midpoint ORDER BY 3 DESC)AS med_range_age_group
FROM patient_risk_base
ORDER BY age_midpoint,med_range_age_group;


WITH patient_risk_base AS (
SELECT
encounter_id, number_inpatient, readmitted,
CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS is_readmitted_30
FROM diabetic_data_dedup
)
SELECT
encounter_id,
number_inpatient,
NTILE (4) OVER (ORDER BY number_inpatient DESC) as risk_quartile
FROM patient_risk_base;

WITH patient_risk_base AS (
	SELECT 
		encounter_id, number_inpatient, readmitted, 
        CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END AS is_readmitted_30
     FROM diabetic_data_dedup
)
SELECT
	encounter_id, 
    number_inpatient, 
    NTILE(4) OVER (ORDER BY number_inpatient DESC) as risk_quartile
FROM patient_risk_base;


SELECT
	encounter_id, 
    num_medications, 
    CASE
		WHEN num_medications <= 10 THEN 'Low'
        WHEN num_medications BETWEEN 11 AND 20 THEN 'Medium'
        ELSE 'HIGH'
	END AS medication_burden_tier, 
    CASE
		WHEN number_diagnoses <= 5 THEN 'Low Complexity'
        WHEN number_diagnoses BETWEEN 6 AND 9 THEN 'Moderate Complexity'
        ELSE 'High Complexity'
	END AS diagnosis_complexity_tier
FROM diabetic_data_dedup;



-- diag_1 notes
-- 390–459: Diseases of the circulatory system
-- 460–519: Diseases of the respiratory system
-- 520–579: Diseases of the digestive system
-- 580–629: Diseases of the genitourinary system
-- 800–999: Injury and poisoning


WITH diag_categorized AS (
    SELECT
        encounter_id,
        readmitted,
        CASE
            WHEN diag_1 LIKE '250%' THEN 'Diabetes'
            WHEN diag_1 ~ '^[0-9]{3}' 
                 AND LEFT(diag_1, 3)::INTEGER BETWEEN 390 AND 459
                THEN 'Circulatory'
            WHEN diag_1 ~ '^[0-9]{3}'
                 AND LEFT(diag_1, 3)::INTEGER BETWEEN 460 AND 519
                THEN 'Respiratory'
            WHEN diag_1 ~ '^[0-9]{3}'
                 AND LEFT(diag_1, 3)::INTEGER BETWEEN 520 AND 579
                THEN 'Digestive'
            WHEN diag_1 ~ '^[0-9]{3}'
                 AND LEFT(diag_1, 3)::INTEGER BETWEEN 580 AND 629
                THEN 'Genitourinary'
            WHEN diag_1 ~ '^[0-9]{3}'
                 AND LEFT(diag_1, 3)::INTEGER BETWEEN 800 AND 999
                THEN 'Injury'
            ELSE 'Other'
        END AS diagnosis_category,
        CASE
            WHEN readmitted = '<30' THEN 1
            ELSE 0
        END AS is_readmitted_30
    FROM diabetic_data_dedup
    WHERE diag_1 IS NOT NULL
)
SELECT
    diagnosis_category,
    COUNT(*) AS total_encounters,
   ROUND(AVG(is_readmitted_30) * 100, 1) AS readmission_rate_pct
FROM diag_categorized
GROUP BY diagnosis_category
HAVING AVG(is_readmitted_30) > (
    SELECT AVG(is_readmitted_30)
    FROM diag_categorized
)
ORDER BY readmission_rate_pct DESC;
"diagnosis_category"	"total_encounters"	"readmission_rate_pct"
"Injury"	4694	10.8
"Circulatory"	21316	9.7
"Diabetes"	5748	9.1



-- KEY FINDINGS

-- Finding 1. Top diagnosis categories driving readmission
-- Finding 2. Does a medication change at discharge affect readmission?

SELECT
	change, 
    COUNT(*) as total_encounters,
	ROUND(SUM((readmitted = '<30')::INT)*100.0 / COUNT(*), 1) AS readmission_rate_pct
FROM diabetic_data_dedup
GROUP BY change;
"change"	"total_encounters"	"readmission_rate_pct"
"No"	38482	8.6
"Ch"	31491	9.4

-- Finding 3. Discharge disposition impact

SELECT
	m.description as discharge_disposition, 
    COUNT(*) AS total_encounters, 
	ROUND(SUM((d.readmitted = '<30')::INT) * 100.0/ COUNT(*), 1) AS readmission_rate_pct
FROM diabetic_data_dedup as d
JOIN discharge_disposition as m
ON d.discharge_disposition_id = m.discharge_disposition_id
GROUP BY m.description
HAVING COUNT(*) > 100
ORDER BY readmission_rate_pct DESC
LIMIT 10;

-- Finding 4. A1C testing and readmission

SELECT
	A1Cresult, 
    COUNT(*) as total_encounters, 
	ROUND(SUM((readmitted = '<30')::INT)*100.0 / COUNT(*), 1) AS readmission_rate_pct
FROM diabetic_data_dedup
GROUP BY A1Cresult;

"a1cresult"	"total_encounters"	"readmission_rate_pct"
"Norm"	3741	8.6
">7"	2865	8.6
">8"	6239	8.2
"None"	57128	9.1

-- How many total encounters exist?
SELECT DISTINCT COUNT (encounter_id)AS total_encounters
FROM diabetic_patients;
"total_encounters"
101766

-- How many unique patients exist?
SELECT COUNT(DISTINCT patient_nbr) AS unique_patients
FROM diabetic_patients;
"unique_patients"
71518
-- How many patients have exactly one encounter?
WITH patient_cte AS (
    SELECT
        patient_nbr,
        COUNT(encounter_id) AS encounter_count
    FROM diabetic_patients
    GROUP BY patient_nbr
)
SELECT COUNT(*) AS single_encounter_patients
FROM patient_cte
WHERE encounter_count = 1;
"single_encounter_patients"
54745

-- How many patients have more than one encounter?
WITH enc_cte as(
SELECT patient_nbr,count(encounter_id)
FROM diabetic_patients
GROUP BY patient_nbr
HAVING count(encounter_id)>1)
SELECT COUNT(*)AS repeat_patients
FROM enc_cte;

"repeat_patients"
16773

SELECT * FROM diabetic_data_dedup;
SELECT * FROM diabetic_patients;
select * from admission_type;
select * from admission_source;
select * from discharge_disposition;