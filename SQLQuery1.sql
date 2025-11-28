--Step 1:Create a New Database
CREATE DATABASE SubjectChangeDB;
GO

USE SubjectChangeDB;
GO

--Step 2: Create Required Tables
-- Table: SubjectAllotments
CREATE TABLE SubjectAllotments (
    StudentId VARCHAR(50),
    SubjectId VARCHAR(50),
    Is_valid BIT
);

-- Table: SubjectRequest
CREATE TABLE SubjectRequest (
    StudentId VARCHAR(50),
    SubjectId VARCHAR(50)
);

--Step 3: Insert Sample Data
--Data for SubjectAllotments
INSERT INTO SubjectAllotments (StudentId, SubjectId, Is_valid)
VALUES 
('159103036', 'PO1491', 1),
('159103036', 'PO1492', 0),
('159103036', 'PO1493', 0),
('159103036', 'PO1494', 0),
('159103036', 'PO1495', 0);

--Data for SubjectRequest
INSERT INTO SubjectRequest (StudentId, SubjectId)
VALUES 
('159103036', 'PO1496');  -- Requested a new subject

--Step 4: Create the Stored Procedure
CREATE PROCEDURE ProcessSubjectRequests
AS
BEGIN
    DECLARE @StudentId VARCHAR(50);
    DECLARE @RequestedSubjectId VARCHAR(50);
    DECLARE @CurrentSubjectId VARCHAR(50);

    DECLARE subject_cursor CURSOR FOR
    SELECT StudentId, SubjectId FROM SubjectRequest;

    OPEN subject_cursor;

    FETCH NEXT FROM subject_cursor INTO @StudentId, @RequestedSubjectId;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF EXISTS (SELECT 1 FROM SubjectAllotments WHERE StudentId = @StudentId)
        BEGIN
            SELECT @CurrentSubjectId = SubjectId 
            FROM SubjectAllotments 
            WHERE StudentId = @StudentId AND Is_valid = 1;

            IF @CurrentSubjectId IS NULL OR @CurrentSubjectId <> @RequestedSubjectId
            BEGIN
                UPDATE SubjectAllotments
                SET Is_valid = 0
                WHERE StudentId = @StudentId;

                INSERT INTO SubjectAllotments (StudentId, SubjectId, Is_valid)
                VALUES (@StudentId, @RequestedSubjectId, 1);
            END
        END
        ELSE
        BEGIN
            INSERT INTO SubjectAllotments (StudentId, SubjectId, Is_valid)
            VALUES (@StudentId, @RequestedSubjectId, 1);
        END

        FETCH NEXT FROM subject_cursor INTO @StudentId, @RequestedSubjectId;
    END

    CLOSE subject_cursor;
    DEALLOCATE subject_cursor;
END;

--Step 5: Execute the Procedure
EXEC ProcessSubjectRequests;

--Step 6: View the Updated Table
SELECT * FROM SubjectAllotments
WHERE StudentId = '159103036';