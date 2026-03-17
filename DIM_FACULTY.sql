USE STU_DENT;
SELECT * FROM DIM_FACULTY;

UPDATE DIM_FACULTY
SET Gender = CASE
  WHEN LOWER(TRIM(Gender)) LIKE 'male%'   THEN 'MALE'
  WHEN LOWER(TRIM(Gender)) LIKE 'female%' THEN 'FEMALE'
  ELSE Gender
END
WHERE Gender IS NOT NULL AND TRIM(Gender) <> '';

UPDATE DIM_FACULTY
SET Phone = REPLACE(LOWER(Phone), 'one', '1')
WHERE LOWER(Phone) LIKE '%one%';
UPDATE DIM_FACULTY
SET Designation = 'Associate Professor'
WHERE LOWER(TRIM(Designation)) LIKE 'associate%prof%';

ALTER TABLE DIM_FACULTY ADD COLUMN GenderCode TINYINT;

UPDATE DIM_FACULTY
SET GenderCode =
  CASE
    WHEN UPPER(TRIM(Gender))='MALE' THEN 1
    WHEN UPPER(TRIM(Gender))='FEMALE' THEN 2
    ELSE 0
  END;
  
SELECT FacultyName, Gender, Email, Phone, Department, Designation, COUNT(*) AS cnt
FROM DIM_FACULTY
GROUP BY FacultyName, Gender, Email, Phone, Department, Designation
HAVING COUNT(*) > 1;



