USE STU_DENT;
SELECT * FROM MAIN_ENROLLMENT;

set sql_safe_updates =0;

UPDATE MAIN_ENROLLMENT
SET Semester = 3
WHERE Semester = 'three';

UPDATE MAIN_ENROLLMENT
SET Section = upper(section);
SET SQL_SAFE_UPDATES = 0;

update main_enrollment
set AdmissionDate=
STR_TO_DATE(TRIM(AdmissionDate), '%W, %M %e,%Y')
where AdmissionDate like '%,% %,%';

UPDATE main_enrollment
SET EnrollmentStatus = 'ACTIVE'
WHERE UPPER(TRIM(EnrollmentStatus)) = 'AC';

UPDATE main_enrollment
SET AttendancePct = ROUND(AttendancePct, 0)
WHERE AttendancePct IS NOT NULL;

UPDATE main_enrollment
SET Grade = CASE
  WHEN COALESCE(TotalMarks,0) >= 90 THEN 'A'
  WHEN COALESCE(TotalMarks,0) >= 80 THEN 'B'
  WHEN COALESCE(TotalMarks,0) >= 70 THEN 'C'
  WHEN COALESCE(TotalMarks,0) >= 50 THEN 'D'
  ELSE 'F'
END
WHERE EnrollmentID IS NOT NULL;
select * from main_enrollment;

ALTER TABLE main_enrollment ADD COLUMN Result VARCHAR(10);
UPDATE main_enrollment
SET Result = CASE
  WHEN COALESCE(TotalMarks,0) >= 50 THEN 'PASS'
  ELSE 'FAIL'
END
WHERE EnrollmentID IS NOT NULL;
ALTER TABLE main_enrollment ADD COLUMN FeeStatus VARCHAR(20);

UPDATE main_enrollment
SET FeeDueINR = 0
WHERE FeeDueINR IS NULL OR TRIM(FeeDueINR) = '';

SELECT COUNT(*) AS zero_count
FROM main_enrollment
WHERE FeeDueINR = 0;

UPDATE main_enrollment
SET FeeDueINR = 0
WHERE FeeDueINR IS NULL
   OR TRIM(CAST(FeeDueINR AS CHAR)) = ''
   OR TRIM(CAST(FeeDueINR AS CHAR)) = '0';
   
   select * from main_enrollment;
   
UPDATE main_enrollment
SET FeeStatus = CASE
  WHEN UPPER(TRIM(EnrollmentStatus)) = 'COMPLETED' THEN 'PAID'
  WHEN UPPER(TRIM(EnrollmentStatus)) = 'ACTIVE'    THEN 'PENDING'
  ELSE FeeStatus
END
WHERE EnrollmentID IS NOT NULL;

ALTER TABLE main_enrollment ADD COLUMN FeeRisk VARCHAR(10);

UPDATE main_enrollment
SET FeeRisk = CASE
  WHEN COALESCE(FeeDueINR,0) >= 5000 THEN 'HIGH'
  WHEN COALESCE(FeeDueINR,0) >= 2000 THEN 'MED'
  WHEN COALESCE(FeeDueINR,0) > 0     THEN 'LOW'
  ELSE 'NONE'
END
WHERE EnrollmentID IS NOT NULL;

select * from main_enrollment;

SELECT StudentID, CourseID, COUNT(*) AS cnt
FROM main_enrollment
GROUP BY StudentID, CourseID
HAVING COUNT(*) > 1;

DELETE FROM main_enrollment
WHERE EnrollmentID IN (
  SELECT EnrollmentID FROM (
    SELECT EnrollmentID,
           ROW_NUMBER() OVER (
             PARTITION BY StudentID, CourseID
             ORDER BY AdmissionDate DESC, EnrollmentID DESC
           ) AS rn
    FROM main_enrollment
  ) x
  WHERE rn > 1
);
--  AGGREGATIVE FUNCTIONS
SELECT COUNT(*) AS total_rows
FROM main_enrollment;

SELECT
  CourseID,
  COUNT(*) AS student_cnt,
  ROUND(AVG(COALESCE(TotalMarks,0)),2) AS avg_total,
  MAX(COALESCE(TotalMarks,0)) AS max_total,
  MIN(COALESCE(TotalMarks,0)) AS min_total
FROM main_enrollment
GROUP BY CourseID
ORDER BY student_cnt DESC;

SELECT Grade, COUNT(*) AS cnt
FROM main_enrollment
GROUP BY Grade
ORDER BY Grade;

SELECT Result, COUNT(*) AS cnt
FROM main_enrollment
GROUP BY Result;

SELECT
  MAX(COALESCE(TotalMarks,0)) AS max_total,
  MIN(COALESCE(TotalMarks,0)) AS min_total,
  ROUND(AVG(COALESCE(TotalMarks,0)),2) AS avg_total
FROM main_enrollment;

UPDATE main_enrollment
SET
  StudentID       = NULLIF(TRIM(StudentID),''),
  CourseID        = NULLIF(TRIM(CourseID),''),
  FacultyID       = NULLIF(TRIM(FacultyID),''),
  AcademicYear    = NULLIF(TRIM(AcademicYear),''),
  Section         = NULLIF(TRIM(Section),''),
  EnrollmentStatus= NULLIF(TRIM(EnrollmentStatus),''),
  Grade           = NULLIF(TRIM(Grade),''),
  Result          = NULLIF(TRIM(Result),''),
  FeeStatus       = NULLIF(TRIM(FeeStatus),''),
  FeeRisk         = NULLIF(TRIM(FeeRisk),'')
WHERE EnrollmentID IS NOT NULL;

select * from main_enrollment;
SELECT COUNT(*) AS null_rows
FROM main_enrollment
WHERE StudentID IS NULL OR CourseID IS NULL OR FacultyID IS NULL
   OR AcademicYear IS NULL OR Section IS NULL OR EnrollmentStatus IS NULL
   OR Grade IS NULL OR Result IS NULL OR FeeStatus IS NULL OR FeeRisk IS NULL;
SET SQL_SAFE_UPDATES = 0;

USE STU_DENT;
SET SQL_SAFE_UPDATES = 0;

UPDATE MAIN_ENROLLMENT
SET AdmissionDate = '2023-10-10'
WHERE EnrollmentID = 10000006;

SELECT *
FROM MAIN_ENROLLMENT
WHERE
  StudentID IS NULL OR TRIM(StudentID) = ''
  OR CourseID IS NULL OR TRIM(CourseID) = ''
  OR FacultyID IS NULL OR TRIM(FacultyID) = ''
  OR AcademicYear IS NULL OR TRIM(AcademicYear) = ''
  OR Section IS NULL OR TRIM(Section) = ''
  OR AdmissionDate IS NULL
  OR EnrollmentStatus IS NULL OR TRIM(EnrollmentStatus) = '';