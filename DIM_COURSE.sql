USE STU_DENT;
SELECT * FROM DIM_COURSE;
UPDATE DIM_COURSE
SET
  Department = CASE
    WHEN LOWER(TRIM(Department)) = 'eng' THEN 'English'
    ELSE Department
  END,
  ProgramLevel = CASE
    WHEN LOWER(TRIM(ProgramLevel)) = 'ug' THEN 'UG'
    ELSE ProgramLevel
  END
WHERE (Department IS NOT NULL AND TRIM(Department) <> '')
   OR (ProgramLevel IS NOT NULL AND TRIM(ProgramLevel) <> '');
UPDATE DIM_COURSE
SET Credits = CASE
  WHEN LOWER(TRIM(Credits)) = 'one'   THEN 1
  WHEN LOWER(TRIM(Credits)) = 'two'   THEN 2
  WHEN LOWER(TRIM(Credits)) = 'three' THEN 3
  WHEN LOWER(TRIM(Credits)) = 'four'  THEN 4
  WHEN LOWER(TRIM(Credits)) = 'five'  THEN 5
  ELSE Credits
END;
UPDATE DIM_COURSE
SET
  Credits = CASE
    WHEN Credits IS NULL OR TRIM(Credits) = '' THEN 0
    ELSE Credits
  END,
  DurationWeeks = CASE
    WHEN DurationWeeks IS NULL OR TRIM(DurationWeeks) = '' THEN 0
    ELSE DurationWeeks
  END
WHERE (Credits IS NULL OR TRIM(Credits) = '')
   OR (DurationWeeks IS NULL OR TRIM(DurationWeeks) = '');
ALTER TABLE DIM_COURSE ADD COLUMN TotalHours INT;

UPDATE DIM_COURSE
SET TotalHours = Credits * 15;
ALTER TABLE DIM_COURSE ADD COLUMN CourseType VARCHAR(20);

UPDATE DIM_COURSE
SET CourseType = CASE
  WHEN DurationWeeks IS NULL OR DurationWeeks = 0 THEN '(blank)'
  WHEN DurationWeeks <= 4 THEN 'Short'
  WHEN DurationWeeks <= 8 THEN 'Medium'
  ELSE 'Long'
END;
ALTER TABLE DIM_COURSE ADD COLUMN FeePerWeek DECIMAL(10,2);
ALTER TABLE DIM_COURSE
ADD COLUMN EMI_INR DECIMAL(12,2);
UPDATE DIM_COURSE
SET EMI_INR =
  CASE 
    WHEN CourseFeeINR IS NULL OR CourseFeeINR = 0 THEN 0
    ELSE ROUND(
      (CourseFeeINR * (12/12/100) * POW(1 + (12/12/100), 12))
      / (POW(1 + (12/12/100), 12) - 1)
    , 2)
  END;
ALTER TABLE DIM_COURSE
ADD COLUMN EMI_1PCT_1YR DECIMAL(12,2);
UPDATE DIM_COURSE
SET EMI_1PCT_1YR =
  CASE 
    WHEN CourseFeeINR IS NULL OR CourseFeeINR = 0 THEN 0
    ELSE ROUND(
      (CourseFeeINR * (0.01/12) * POW(1 + (0.01/12), 12))
      / (POW(1 + (0.01/12), 12) - 1)
    , 2)
  END;
ALTER TABLE DIM_COURSE
DROP COLUMN EMI_INR;
ALTER TABLE DIM_COURSE
DROP COLUMN CourseType;
SELECT 
  CourseID, CourseName, Department, ProgramLevel, Credits, CourseFeeINR, DurationWeeks, TotalHours, EMI_1PCT_1YR,
  COUNT(*) AS cnt
FROM DIM_COURSE
GROUP BY 
  CourseID, CourseName, Department, ProgramLevel, Credits, CourseFeeINR, DurationWeeks, TotalHours, EMI_1PCT_1YR
HAVING COUNT(*) > 1;
