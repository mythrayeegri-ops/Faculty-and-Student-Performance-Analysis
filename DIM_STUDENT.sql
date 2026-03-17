USE STU_DENT;
set sql_safe_updates =0;

SELECT * FROM DIM_STUDENT;
UPDATE DIM_STUDENT
SET Gender = CASE
  WHEN LOWER(TRIM(Gender)) = 'female' THEN 'F'
  WHEN LOWER(TRIM(Gender)) = 'male'   THEN 'M'
  ELSE Gender
END
WHERE Gender IS NOT NULL;

UPDATE DIM_STUDENT
SET DOB_NEW = STR_TO_DATE(TRIM(DOB), '%m/%d/%Y')
WHERE DOB IS NOT NULL AND TRIM(DOB) <> '';

ALTER TABLE DIM_STUDENT DROP COLUMN DOB;
ALTER TABLE DIM_STUDENT CHANGE DOB_NEW DOB DATE;

SELECT StudentID, DOB FROM DIM_STUDENT LIMIT 20;
UPDATE DIM_STUDENT
SET City = CASE
  WHEN LOWER(TRIM(City)) IN ('cbe','coimbatore') THEN 'Coimbatore'
  WHEN LOWER(TRIM(City)) IN ('kol','kolkata')    THEN 'Kolkata'
  WHEN LOWER(TRIM(City)) IN ('dh','delhi')       THEN 'Delhi'
  ELSE City
END
WHERE City IS NOT NULL AND TRIM(City) <> '';

UPDATE DIM_STUDENT
SET
  Phone = CASE WHEN Phone IS NULL OR TRIM(Phone) = '' THEN '(blank)' ELSE Phone END,
  Email = CASE WHEN Email IS NULL OR TRIM(Email) = '' THEN '(blank)' ELSE Email END
WHERE (Phone IS NULL OR TRIM(Phone) = '')
   OR (Email IS NULL OR TRIM(Email) = '');
   
ALTER TABLE DIM_STUDENT
DROP COLUMN MyUnknownColumn;

SHOW COLUMNS FROM DIM_STUDENT;
WITH cte AS (
  SELECT StudentID,
         ROW_NUMBER() OVER (
           PARTITION BY
             TRIM(LOWER(FullName)),
             DOB,
             TRIM(Phone),
             TRIM(LOWER(Email)),
             TRIM(LOWER(City)),
             TRIM(LOWER(Gender))
           ORDER BY StudentID
         ) AS rn
  FROM DIM_STUDENT
)
DELETE FROM DIM_STUDENT
WHERE StudentID IN (
  SELECT StudentID FROM cte WHERE rn > 1
);
WITH cte AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             TRIM(LOWER(FullName)), DOB, TRIM(Phone),
             TRIM(LOWER(Email)), TRIM(LOWER(City)), TRIM(LOWER(Gender))
           ORDER BY StudentID
         ) AS rn
  FROM DIM_STUDENT
)
SELECT * FROM cte
WHERE rn > 1;
ALTER TABLE DIM_STUDENT ADD COLUMN Age INT;

UPDATE DIM_STUDENT
SET Age = TIMESTAMPDIFF(YEAR, DOB, CURDATE())
WHERE DOB IS NOT NULL;

SELECT StudentID, FullName, DOB, Age
FROM DIM_STUDENT
LIMIT 20;
UPDATE DIM_STUDENT
SET City = CONCAT(UPPER(LEFT(TRIM(City),1)), LOWER(SUBSTRING(TRIM(City),2)))
WHERE City IS NOT NULL AND TRIM(City) <> '';

SELECT FullName, Gender, Phone, Email, City, DOB, COUNT(*) AS cnt
FROM DIM_STUDENT
GROUP BY FullName, Gender, Phone, Email, City, DOB
HAVING COUNT(*) > 1;
