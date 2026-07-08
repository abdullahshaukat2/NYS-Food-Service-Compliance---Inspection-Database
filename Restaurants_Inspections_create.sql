-- Created by Redgate Data Modeler (https://datamodeler.redgate-platform.com)
-- Last modification date: 2026-06-05 00:11:20.627

-- tables
-- Table: CITY
CREATE TABLE CITY (
    city_id number(10)  NOT NULL,
    city_name VARCHAR2(100)  NOT NULL,
    county_id number(10)  NOT NULL,
    CONSTRAINT CITY_pk PRIMARY KEY (city_id)
) ;

-- Table: COUNTY
CREATE TABLE COUNTY (
    county_id number(10)  NOT NULL,
    county_name VARCHAR2(100)  NOT NULL,
    CONSTRAINT COUNTY_pk PRIMARY KEY (county_id)
) ;

-- Table: FACILITY
CREATE TABLE FACILITY (
    facility_id number(10)  NOT NULL,
    facility_name varchar2(300)  NOT NULL,
    facility_address varchar2(300)  NOT NULL,
    location_lat number(9,6)  NOT NULL,
    location_long number(9,6)  NOT NULL,
    state_code CHAR(2)  NOT NULL,
    facility_type_id number(10)  NOT NULL,
    municipality_id number(10)  NOT NULL,
    city_id number(10)  NOT NULL,
    zipcode varchar2(10)  NOT NULL,
    CONSTRAINT FACILITY_pk PRIMARY KEY (facility_id)
) ;

-- Table: FACILITY_TYPE
CREATE TABLE FACILITY_TYPE (
    facility_type_id number(10)  NOT NULL,
    facility_type_discription varchar2(200)  NOT NULL,
    CONSTRAINT FACILITY_TYPE_pk PRIMARY KEY (facility_type_id)
) ;

-- Table: INSPECTION
CREATE TABLE INSPECTION (
    inspection_id number(10)  NOT NULL,
    inspection_date DATE  NOT NULL,
    total_critical_violations number(3)  NOT NULL,
    total_critical_not_corrected number(3)  NOT NULL,
    total_noncritical_violations number(3)  NOT NULL,
    inspection_comments varchar2(2000)  NULL,
    inspection_type_id number(10)  NOT NULL,
    facility_id number(10)  NOT NULL,
    nys_health_operation_id number(10)  NOT NULL,
    lhd_id number(10)  NOT NULL,
    CONSTRAINT INSPECTION_pk PRIMARY KEY (inspection_id)
) ;

-- Table: INSPECTION_TYPE
CREATE TABLE INSPECTION_TYPE (
    inspection_type_id number(10)  NOT NULL,
    inspection_type_name varchar2(255)  NOT NULL,
    CONSTRAINT INSPECTION_TYPE_pk PRIMARY KEY (inspection_type_id)
) ;

-- Table: INSPECTION_VIOLATION
CREATE TABLE INSPECTION_VIOLATION (
    Inspection_id number(10)  NOT NULL,
    violation_code varchar2(255)  NOT NULL,
    CONSTRAINT INSPECTION_VIOLATION_pk PRIMARY KEY (Inspection_id,violation_code)
) ;

-- Table: LOCAL_HEALTH_DEPARTMENT
CREATE TABLE LOCAL_HEALTH_DEPARTMENT (
    lhd_id number(10)  NOT NULL,
    department_name VARCHAR2(150)  NOT NULL,
    CONSTRAINT LOCAL_HEALTH_DEPARTMENT_pk PRIMARY KEY (lhd_id)
) ;

-- Table: MUNICIPALITY
CREATE TABLE MUNICIPALITY (
    municipality_id number(10)  NOT NULL,
    municipality_name VARCHAR2(100)  NOT NULL,
    gazetteer_code VARCHAR2(20)  NOT NULL,
    CONSTRAINT MUNICIPALITY_pk PRIMARY KEY (municipality_id)
) ;

-- Table: OPERATION
CREATE TABLE OPERATION (
    nys_health_operation_id number(10)  NOT NULL,
    operation_name varchar2(255)  NOT NULL,
    operator_id number(10)  NULL,
    permit_id number(10)  NULL,
    CONSTRAINT OPERATION_pk PRIMARY KEY (nys_health_operation_id)
) ;

-- Table: OPERATOR
CREATE TABLE OPERATOR (
    operator_id number(10)  NOT NULL,
    first_name varchar2(255)  NOT NULL,
    last_name varchar2(255)  NOT NULL,
    CONSTRAINT OPERATOR_pk PRIMARY KEY (operator_id)
) ;

-- Table: PERMIT
CREATE TABLE PERMIT (
    permit_id number(10)  NOT NULL,
    permit_expiration_date DATE  NOT NULL,
    permitted_d_b_a varchar2(200)  NOT NULL,
    permitted_corp_name varchar2(255)  NOT NULL,
    CONSTRAINT PERMIT_pk PRIMARY KEY (permit_id)
) ;

-- Table: VIOLATIONS
CREATE TABLE VIOLATIONS (
    violation_code varchar2(255)  NOT NULL,
    violation_description varchar2(2000)  NOT NULL,
    CONSTRAINT VIOLATIONS_pk PRIMARY KEY (violation_code)
) ;

-- foreign keys
-- Reference: CITY_COUNTY (table: CITY)
ALTER TABLE CITY ADD CONSTRAINT CITY_COUNTY
    FOREIGN KEY (county_id)
    REFERENCES COUNTY (county_id);

-- Reference: FACILITY_CITY (table: FACILITY)
ALTER TABLE FACILITY ADD CONSTRAINT FACILITY_CITY
    FOREIGN KEY (city_id)
    REFERENCES CITY (city_id);

-- Reference: FACILITY_FACILITY_TYPE (table: FACILITY)
ALTER TABLE FACILITY ADD CONSTRAINT FACILITY_FACILITY_TYPE
    FOREIGN KEY (facility_type_id)
    REFERENCES FACILITY_TYPE (facility_type_id);

-- Reference: FACILITY_MUNICIPALITY (table: FACILITY)
ALTER TABLE FACILITY ADD CONSTRAINT FACILITY_MUNICIPALITY
    FOREIGN KEY (municipality_id)
    REFERENCES MUNICIPALITY (municipality_id);

-- Reference: FK_INSPECTION_LHD (table: INSPECTION)
ALTER TABLE INSPECTION ADD CONSTRAINT FK_INSPECTION_LHD
    FOREIGN KEY (lhd_id)
    REFERENCES LOCAL_HEALTH_DEPARTMENT (lhd_id);

-- Reference: IFK_INSPVIOL_VIOL (table: INSPECTION_VIOLATION)
ALTER TABLE INSPECTION_VIOLATION ADD CONSTRAINT IFK_INSPVIOL_VIOL
    FOREIGN KEY (Inspection_id)
    REFERENCES INSPECTION (inspection_id);

-- Reference: INSPECTION_FACILITY (table: INSPECTION)
ALTER TABLE INSPECTION ADD CONSTRAINT INSPECTION_FACILITY
    FOREIGN KEY (facility_id)
    REFERENCES FACILITY (facility_id);

-- Reference: INSPECTION_INSPECTION_TYPE (table: INSPECTION)
ALTER TABLE INSPECTION ADD CONSTRAINT INSPECTION_INSPECTION_TYPE
    FOREIGN KEY (inspection_type_id)
    REFERENCES INSPECTION_TYPE (inspection_type_id);

-- Reference: INSPECTION_OPERATION (table: INSPECTION)
ALTER TABLE INSPECTION ADD CONSTRAINT INSPECTION_OPERATION
    FOREIGN KEY (nys_health_operation_id)
    REFERENCES OPERATION (nys_health_operation_id);

-- Reference: INSPECTION_VIOLATION_VIOL_TYPE (table: INSPECTION_VIOLATION)
ALTER TABLE INSPECTION_VIOLATION ADD CONSTRAINT INSPECTION_VIOLATION_VIOL_TYPE
    FOREIGN KEY (violation_code)
    REFERENCES VIOLATIONS (violation_code);

-- Reference: OPERATION_OPERATOR (table: OPERATION)
ALTER TABLE OPERATION ADD CONSTRAINT OPERATION_OPERATOR
    FOREIGN KEY (operator_id)
    REFERENCES OPERATOR (operator_id);

-- Reference: OPERATION_PERMIT (table: OPERATION)
ALTER TABLE OPERATION ADD CONSTRAINT OPERATION_PERMIT
    FOREIGN KEY (permit_id)
    REFERENCES PERMIT (permit_id);

-- End of file.

-- DML

INSERT INTO COUNTY (county_id, county_name)
SELECT DISTINCT
       DENSE_RANK() OVER (ORDER BY COUNTY),
       COUNTY
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE COUNTY IS NOT NULL;

INSERT INTO MUNICIPALITY (municipality_id, municipality_name, gazetteer_code)
SELECT DISTINCT
       DENSE_RANK() OVER
       (ORDER BY MUNICIPALITY, NYSDOH_GAZETTEER_1980),
       MUNICIPALITY,
       NYSDOH_GAZETTEER_1980
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE MUNICIPALITY IS NOT NULL;

INSERT INTO FACILITY_TYPE
(
 facility_type_id,
 facility_type_discription
)
SELECT DISTINCT
       DENSE_RANK() OVER (ORDER BY DESCRIPTION),
       DESCRIPTION
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE DESCRIPTION IS NOT NULL;

INSERT INTO INSPECTION_TYPE
(
 inspection_type_id,
 inspection_type_name
)
SELECT DISTINCT
       DENSE_RANK() OVER (ORDER BY INSPECTION_TYPE),
       INSPECTION_TYPE
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE INSPECTION_TYPE IS NOT NULL;

INSERT INTO LOCAL_HEALTH_DEPARTMENT
(
 lhd_id,
 department_name
)
SELECT DISTINCT
       DENSE_RANK() OVER
       (ORDER BY LOCAL_HEALTH_DEPARTMENT),
       LOCAL_HEALTH_DEPARTMENT
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE LOCAL_HEALTH_DEPARTMENT IS NOT NULL;

INSERT INTO CITY
(
 city_id,
 city_name,
 county_id
)
SELECT DISTINCT
       DENSE_RANK() OVER
       (ORDER BY d.COUNTY, d.CITY),
       d.CITY,
       c.county_id
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION d
JOIN COUNTY c
  ON c.county_name = d.COUNTY
WHERE d.CITY IS NOT NULL;

INSERT INTO OPERATOR
(
 operator_id,
 first_name,
 last_name
)
SELECT DISTINCT
       DENSE_RANK() OVER
       (
         ORDER BY
         PERM_OPERATOR_LAST_NAME,
         PERM_OPERATOR_FIRST_NAME
       ),
       PERM_OPERATOR_FIRST_NAME,
       PERM_OPERATOR_LAST_NAME
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE PERM_OPERATOR_LAST_NAME IS NOT NULL
  AND PERM_OPERATOR_FIRST_NAME IS NOT NULL;
  
INSERT INTO PERMIT
(
 permit_id,
 permit_expiration_date,
 permitted_d_b_a,
 permitted_corp_name
)
SELECT DISTINCT
       DENSE_RANK() OVER
       (
         ORDER BY
         PERMITTED_D_B_A,
         PERMIT_EXPIRATION_DATE,
         PERMITTED_CORP_NAME
       ),
       TO_DATE(PERMIT_EXPIRATION_DATE,'DD-MON-YY'),
       PERMITTED_D_B_A,
       PERMITTED_CORP_NAME
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE PERMITTED_D_B_A IS NOT NULL
  AND PERMIT_EXPIRATION_DATE IS NOT NULL;


INSERT INTO OPERATION
(
    nys_health_operation_id,
    operation_name,
    operator_id,
    permit_id
)
SELECT
       d.NYS_HEALTH_OPERATION_ID,
       MIN(d.OPERATION_NAME),
       MIN(op.operator_id),
       MIN(p.permit_id)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION d

LEFT JOIN OPERATOR op
       ON op.first_name = d.PERM_OPERATOR_FIRST_NAME
      AND op.last_name  = d.PERM_OPERATOR_LAST_NAME

LEFT JOIN PERMIT p
       ON p.permitted_d_b_a = d.PERMITTED_D_B_A
      AND p.permit_expiration_date =
          TO_DATE(d.PERMIT_EXPIRATION_DATE,'DD-MON-YY')

WHERE d.NYS_HEALTH_OPERATION_ID IS NOT NULL

GROUP BY d.NYS_HEALTH_OPERATION_ID;

INSERT INTO INSPECTION
(
    inspection_id,
    inspection_date,
    total_critical_violations,
    total_critical_not_corrected,
    total_noncritical_violations,
    inspection_comments,
    inspection_type_id,
    facility_id,
    nys_health_operation_id,
    lhd_id
)
SELECT
    DENSE_RANK() OVER
    (
      ORDER BY
      inspection_date,
      facility_id,
      inspection_type_id,
      nys_health_operation_id,
      lhd_id
    ),

    inspection_date,
    total_critical_violations,
    total_critical_not_corrected,
    total_noncritical_violations,
    inspection_comments,
    inspection_type_id,
    facility_id,
    nys_health_operation_id,
    lhd_id

FROM
(
    SELECT DISTINCT

           TO_DATE(d.LAST_INSPECTED,'DD-MON-YY') AS inspection_date,

           d.TOTAL_CRITICAL_VIOLATIONS AS total_critical_violations,

           d.TOTAL_CRITICAL_NOT_CORRECTED AS total_critical_not_corrected,

           d.TOTAL_NONCRITICAL_VIOLATIONS AS total_noncritical_violations,

           d.INSPECTION_COMMENTS AS inspection_comments,

           it.inspection_type_id,

           f.facility_id,

           d.NYS_HEALTH_OPERATION_ID AS nys_health_operation_id,

           lhd.lhd_id

    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION d

    JOIN INSPECTION_TYPE it
      ON it.inspection_type_name = d.INSPECTION_TYPE

    JOIN FACILITY f
      ON f.facility_name = d.FACILITY
     AND f.facility_address = d.FACILITY_ADDRESS

    JOIN LOCAL_HEALTH_DEPARTMENT lhd
      ON lhd.department_name = d.LOCAL_HEALTH_DEPARTMENT

    WHERE d.LAST_INSPECTED IS NOT NULL
      AND d.TOTAL_CRITICAL_VIOLATIONS IS NOT NULL
      AND d.TOTAL_CRITICAL_NOT_CORRECTED IS NOT NULL
      AND d.TOTAL_NONCRITICAL_VIOLATIONS IS NOT NULL
);

INSERT INTO VIOLATIONS
(
    violation_code,
    violation_description
)
SELECT DISTINCT

       SUBSTR(
           VIOLATIONS,
           6,
           INSTR(VIOLATIONS,'-') - 6
       ),

       SUBSTR(
           VIOLATIONS,
           INSTR(VIOLATIONS,'-') + 1,
           INSTR(VIOLATIONS,';') - INSTR(VIOLATIONS,'-') - 1
       )

FROM hc848.DATA_RESTAURANT_LAST_INSPECTION

WHERE VIOLATIONS <> 'No violations found.';


INSERT INTO INSPECTION_VIOLATION
(
    inspection_id,
    violation_code
)
SELECT DISTINCT

       i.inspection_id,

       SUBSTR(
           d.VIOLATIONS,
           6,
           INSTR(d.VIOLATIONS,'-') - 6
       )

FROM hc848.DATA_RESTAURANT_LAST_INSPECTION d

JOIN FACILITY f
  ON f.facility_name = d.FACILITY
 AND f.facility_address = d.FACILITY_ADDRESS

JOIN INSPECTION i
  ON i.facility_id = f.facility_id
 AND i.nys_health_operation_id = d.NYS_HEALTH_OPERATION_ID

WHERE d.VIOLATIONS <> 'No violations found.';


-- queries

SELECT *
FROM
(
    SELECT
        DENSE_RANK() OVER
        (
            ORDER BY SUM(i.total_critical_violations) DESC
        ) AS county_rank,

        co.county_name,

        SUM(i.total_critical_violations) AS total_critical_violations

    FROM COUNTY co

    JOIN CITY c
      ON c.county_id = co.county_id

    JOIN FACILITY f
      ON f.city_id = c.city_id

    JOIN INSPECTION i
      ON i.facility_id = f.facility_id

    GROUP BY co.county_name
)
WHERE county_rank <= 10
ORDER BY county_rank;


SELECT USER,
    RANK() OVER (ORDER BY SUM(i.total_critical_violations) DESC) AS rank,
    c.county_name,
    SUM(i.total_critical_violations) AS total_critical_violations
FROM INSPECTION i
JOIN FACILITY f
  ON f.facility_id = i.facility_id
JOIN CITY ci
  ON ci.city_id = f.city_id
JOIN COUNTY c
  ON c.county_id = ci.county_id
GROUP BY c.county_name
ORDER BY total_critical_violations DESC
FETCH FIRST 10 ROWS ONLY;

SELECT USER,
    ROUND(
        SUM(i.total_critical_not_corrected) /
        NULLIF(SUM(i.total_critical_violations), 0) * 100,
        2
    ) AS pct_not_corrected
FROM INSPECTION i
JOIN FACILITY f
  ON f.facility_id = i.facility_id
WHERE f.location_lat  BETWEEN 41.5 AND 42.5
  AND f.location_long BETWEEN -74.5 AND -73.9;
  
  
SELECT USER,
    inspection_type_name,
    violation_code,
    violation_description,
    violation_count,
    rank_within_type
FROM
(
    SELECT
        it.inspection_type_name,
        v.violation_code,
        v.violation_description,
        COUNT(*) AS violation_count,
        RANK() OVER
        (
            PARTITION BY it.inspection_type_name
            ORDER BY COUNT(*) DESC
        ) AS rank_within_type
    FROM INSPECTION i
    JOIN INSPECTION_TYPE it
      ON it.inspection_type_id = i.inspection_type_id
    JOIN INSPECTION_VIOLATION iv
      ON iv.inspection_id = i.inspection_id
    JOIN VIOLATIONS v
      ON v.violation_code = iv.violation_code
    GROUP BY
        it.inspection_type_name,
        v.violation_code,
        v.violation_description
)
WHERE rank_within_type <= 3
ORDER BY inspection_type_name, rank_within_type;







--rough
SELECT
    ROUND(
        SUM(i.total_critical_not_corrected) /
        NULLIF(SUM(i.total_critical_violations), 0) * 100,
        2
    ) AS pct_not_corrected
FROM INSPECTION i
JOIN FACILITY f
  ON f.facility_id = i.facility_id
WHERE f.location_lat  BETWEEN 41.5 AND 42.5
  AND f.location_long BETWEEN -74.5 AND -73.9;

SELECT COUNT(*) 
FROM FACILITY
WHERE location_lat  BETWEEN 41.5 AND 42.5
  AND location_long BETWEEN 73.9 AND 74.5;

SELECT 
    COUNT(*) AS total_facilities,
    COUNT(location_lat) AS non_null_lat,
    COUNT(location_long) AS non_null_long,
    MIN(location_lat) AS min_lat,
    MAX(location_lat) AS max_lat,
    MIN(location_long) AS min_long,
    MAX(location_long) AS max_long
FROM FACILITY;
SELECT COUNT(*)
FROM INSPECTION_VIOLATION;
SELECT COUNT(*)
FROM INSPECTION;
SELECT COUNT(*)
FROM FACILITY;
SELECT COUNT(*)
FROM FACILITY;

DELETE FROM INSPECTION;
COMMIT;

SELECT VIOLATIONS
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE VIOLATIONS IS NOT NULL
  AND ROWNUM <= 10;
  
SELECT COUNT(DISTINCT
       SUBSTR(
           VIOLATIONS,
           6,
           INSTR(VIOLATIONS,'-') - 6
       ))
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE VIOLATIONS <> 'No violations found.';

DESC INSPECTION;

SELECT COUNT(*)
FROM INSPECTION;
SELECT COUNT(*)
FROM INSPECTION;




ALTER TABLE INSPECTION
MODIFY inspection_comments VARCHAR2(2500);

SELECT COUNT(*)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE TOTAL_CRITICAL_VIOLATIONS IS NULL;

SELECT COUNT(*)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE TOTAL_CRITICAL_NOT_CORRECTED IS NULL;

SELECT COUNT(*)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
WHERE TOTAL_NONCRITICAL_VIOLATIONS IS NULL;

SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           LAST_INSPECTED,
           FACILITY,
           FACILITY_ADDRESS,
           INSPECTION_TYPE,
           TOTAL_CRITICAL_VIOLATIONS,
           TOTAL_CRITICAL_NOT_CORRECTED,
           TOTAL_NONCRITICAL_VIOLATIONS,
           INSPECTION_COMMENTS,
           NYS_HEALTH_OPERATION_ID,
           LOCAL_HEALTH_DEPARTMENT,
           VIOLATIONS
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE LAST_INSPECTED IS NOT NULL
);
DELETE FROM INSPECTION;
COMMIT;

SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           LAST_INSPECTED,
           FACILITY,
           FACILITY_ADDRESS,
           INSPECTION_TYPE,
           TOTAL_CRITICAL_VIOLATIONS,
           TOTAL_CRITICAL_NOT_CORRECTED,
           TOTAL_NONCRITICAL_VIOLATIONS,
           INSPECTION_COMMENTS,
           NYS_HEALTH_OPERATION_ID,
           LOCAL_HEALTH_DEPARTMENT
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE LAST_INSPECTED IS NOT NULL
);

SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           LAST_INSPECTED,
           FACILITY,
           FACILITY_ADDRESS,
           INSPECTION_TYPE,
           TOTAL_CRITICAL_VIOLATIONS,
           TOTAL_CRITICAL_NOT_CORRECTED,
           TOTAL_NONCRITICAL_VIOLATIONS,
           INSPECTION_COMMENTS,
           NYS_HEALTH_OPERATION_ID,
           LOCAL_HEALTH_DEPARTMENT
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE LAST_INSPECTED IS NOT NULL
)
WHERE ROWNUM <= 1;
SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           LAST_INSPECTED,
           FACILITY,
           FACILITY_ADDRESS,
           INSPECTION_TYPE,
           TOTAL_CRITICAL_VIOLATIONS,
           TOTAL_CRITICAL_NOT_CORRECTED,
           TOTAL_NONCRITICAL_VIOLATIONS
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE LAST_INSPECTED IS NOT NULL
);

SELECT COUNT(DISTINCT LAST_INSPECTED || FACILITY || FACILITY_ADDRESS)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION;

SELECT COUNT(*)
FROM INSPECTION;

SELECT COUNT(DISTINCT FACILITY)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION;

SELECT COUNT(DISTINCT FACILITY || FACILITY_ADDRESS)
FROM hc848.DATA_RESTAURANT_LAST_INSPECTION;

DELETE FROM OPERATION;
COMMIT;


SELECT COUNT(*)
FROM OPERATION;
  
SELECT COUNT(*) FROM PERMIT;

DELETE FROM PERMIT;
COMMIT;
  
ALTER TABLE PERMIT
MODIFY permitted_corp_name VARCHAR2(255) NULL;

SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           FACILITY,
           FACILITY_ADDRESS
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE FACILITY IS NOT NULL
);

SELECT COUNT(*)
FROM FACILITY;


SELECT COUNT(*)
FROM (
    SELECT
        FACILITY,
        FACILITY_ADDRESS,
        LOCATION_LAT_LONG,
        COUNT(*)
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE FACILITY IS NOT NULL
    GROUP BY
        FACILITY,
        FACILITY_ADDRESS,
        LOCATION_LAT_LONG
    HAVING COUNT(*) > 1
);


SELECT COUNT(*)
FROM FACILITY;


SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           FACILITY,
           FACILITY_ADDRESS,
           LOCATION_LAT_LONG
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE FACILITY IS NOT NULL
);

SELECT COUNT(*)
FROM (
    SELECT DISTINCT
           FACILITY,
           FACILITY_ADDRESS,
           LOCATION_LAT_LONG,
           DESCRIPTION,
           MUNICIPALITY,
           CITY,
           ZIP_CODE
    FROM hc848.DATA_RESTAURANT_LAST_INSPECTION
    WHERE FACILITY IS NOT NULL
);