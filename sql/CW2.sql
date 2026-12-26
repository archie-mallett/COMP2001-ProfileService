CREATE SCHEMA CW2;
GO


CREATE TABLE CW2.[USER]
(
    UserID INT IDENTITY(1,1) PRIMARY KEY,

    Username VARCHAR(50) NOT NULL UNIQUE,

    Email VARCHAR(100) NOT NULL UNIQUE,

    Role VARCHAR(20) NOT NULL
        CHECK (Role IN ('USER', 'ADMIN')),

    FirstName VARCHAR(50),

    LastName VARCHAR(50),

    Location VARCHAR(100),

    Bio VARCHAR(500),

    DateJoined DATETIME NOT NULL DEFAULT GETDATE(),

    TotalActivities INT NOT NULL DEFAULT 0
        CHECK (TotalActivities >= 0),

    TotalDistance DECIMAL(10,2) NOT NULL DEFAULT 0
        CHECK (TotalDistance >= 0)
);
GO


CREATE TABLE CW2.ACTIVITY
(
    ActivityID INT IDENTITY(1,1) PRIMARY KEY,

    ActivityName VARCHAR(50) NOT NULL UNIQUE
);
GO


CREATE TABLE CW2.USER_ACTIVITY
(
    UserID INT NOT NULL,
    ActivityID INT NOT NULL,

    CONSTRAINT PK_CW2_USER_ACTIVITY
        PRIMARY KEY (UserID, ActivityID),

    CONSTRAINT FK_CW2_USER_ACTIVITY_USER
        FOREIGN KEY (UserID)
        REFERENCES CW2.[USER](UserID),

    CONSTRAINT FK_CW2_USER_ACTIVITY_ACTIVITY
        FOREIGN KEY (ActivityID)
        REFERENCES CW2.ACTIVITY(ActivityID)
);
GO


CREATE TABLE CW2.TRAIL
(
    TrailID INT IDENTITY(1, 1) PRIMARY KEY,

    TrailName VARCHAR(100) NOT NULL UNIQUE 
);
GO


CREATE TABLE CW2.USER_TRAIL
(
    UserID INT NOT NULL,
    TrailID INT NOT NULL,

    CONSTRAINT PK_CW2_USER_TRAIL
        PRIMARY KEY (UserID, TrailID),

    CONSTRAINT FK_CW2_USER_TRAIL_USER
        FOREIGN KEY (UserID)
        REFERENCES CW2.[USER](UserID),

    CONSTRAINT FK_CW2_USER_TRAIL_TRAIL
        FOREIGN KEY (TrailID)
        REFERENCES CW2.TRAIL(TrailID)
);
GO


CREATE TABLE CW2.USER_LOG
(
    LogID INT IDENTITY(1,1) PRIMARY KEY,

    UserID INT,

    Username VARCHAR(50),

    Email VARCHAR(100),

    Role VARCHAR(20),

    DateAdded DATETIME NOT NULL DEFAULT GETDATE()
);
GO


INSERT INTO CW2.[USER]
(
    Username,
    Email,
    Role,
    FirstName,
    LastName,
    Location,
    Bio,
    TotalActivities,
    TotalDistance
)
VALUES
(
    'GraceH',
    'grace@plymouth.ac.uk',
    'USER',
    'Grace',
    'Hopper',
    'Plymouth',
    'Loves hiking',
    15,
    120.50
),
(
    'TimB',
    'tim@plymouth.ac.uk',
    'USER',
    'Tim',
    'Berners-Lee',
    'Exeter',
    'Enjoys walking',
    10,
    80.25
),
(
    'AdaL',
    'ada@plymouth.ac.uk',
    'ADMIN',
    'Ada',
    'Lovelace',
    'Truro',
    'Trail enthusiast',
    22,
    180.75
);
GO


INSERT INTO CW2.ACTIVITY
(
    ActivityName
)
VALUES
('Hiking'),
('Running'),
('Cycling'),
('Walkiing');
GO


INSERT INTO CW2.TRAIL
(
    TrailName
)
VALUES
('Dartmoor Circular Walk'),
('Plymouth Coastal Path'),
('Cornwall Woodland Trail'),
('Exmoor Ridge Walk');
GO


SELECT UserID, Username
FROM CW2.[USER];

SELECT ActivityID, ActivityName
FROM CW2.ACTIVITY;


INSERT INTO CW2.USER_ACTIVITY
(
    UserID,
    ActivityID
)
VALUES
(1,1),
(1,2),
(2,4),
(3,1),
(3,3);
GO


SELECT TrailID, TrailName
FROM CW2.TRAIL
ORDER BY TrailID;


INSERT INTO CW2.USER_TRAIL
(
    UserID,
    TrailID
)
VALUES
(1,1),
(1,2),
(2,4),
(3,3),
(3,1);
GO


CREATE VIEW CW2.vw_UserProfile
AS
SELECT
    U.UserID,
    U.Username,
    U.Email,
    U.Role,
    U.FirstName,
    U.LastName,
    U.Location,
    U.Bio,
    U.TotalActivities,
    U.TotalDistance,
    A.ActivityName,
    T.TrailName
FROM CW2.[USER] U
LEFT JOIN CW2.USER_ACTIVITY UA
    ON U.UserID = UA.UserID
LEFT JOIN CW2.ACTIVITY A
    ON UA.ActivityID = A.ActivityID
LEFT JOIN CW2.USER_TRAIL UT
    ON U.UserID = UT.UserID
LEFT JOIN CW2.TRAIL T
    ON UT.TrailID = T.TrailID;
GO


SELECT *
FROM CW2.vw_UserProfile
ORDER BY UserID, ActivityName, TrailName;


CREATE PROCEDURE CW2.sp_CreateUser
    @Username VARCHAR(50),
    @Email VARCHAR (100),
    @Role VARCHAR (20)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CW2.[USER]
    (
        Username,
        Email,
        Role
    )
    VALUES
    (
        @Username,
        @Email,
        @Role
    );
END;
GO


CREATE PROCEDURE CW2.sp_GetUser
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT *
    FROM CW2.[USER]
    WHERE UserID = @UserID;
END;
GO


CREATE PROCEDURE CW2.sp_UpdateUser
    @UserID INT,
    @Username VARCHAR(50),
    @Email VARCHAR(100),
    @Role VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE CW2.[USER]
    SET
        Username = @Username,
        Email = @Email,
        Role = @Role
    WHERE UserID = @UserID;
END;
GO


CREATE PROCEDURE CW2.sp_DeleteUser
    @UserID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    DELETE FROM CW2.USER_ACTIVITY
    WHERE UserID = @UserID;

    DELETE FROM CW2.USER_TRAIL
    WHERE UserID = @UserID;

    DELETE FROM CW2.[USER]
    WHERE UserID = @UserID;

    COMMIT TRANSACTION;
END;
GO


CREATE TRIGGER CW2.trg_LogNewUser
ON CW2.[USER]
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CW2.USER_LOG
    (
        UserID,
        Username,
        Email,
        Role
    )
    SELECT
        UserID,
        Username,
        Email,
        Role
    FROM inserted;
END;
GO


SELECT UserID, Username, Email, Role
FROM CW2.[USER]
ORDER BY UserID;


EXEC CW2.sp_CreateUser
    @Username = 'TestUser',
    @Email = ' testuser@example.com',
    @Role = 'USER';


SELECT UserID, Username, Email, Role
FROM CW2.[USER]ORDER BY UserID;

SELECT *
FROM CW2.USER_LOG
ORDER BY LogID;


EXEC CW2.sp_GetUser
    @UserID = 4;


EXEC CW2.sp_UpdateUser
    @UserID = 4,
    @Username = 'UpdatedTextUser',
    @Email = 'updatedtestuser@example.com',
    @Role = 'USER';


SELECT UserID, Username, Email, Role
FROM CW2.[USER]
WHERE UserID = 4;


EXEC CW2.sp_DeleteUser
    @UserID = 4;


SELECT UserID, Username, Email, Role
FROM CW2.[USER]
ORDER BY UserID;

SELECT *
FROM CW2.USER_LOG
ORDER BY LogID;


SELECT * FROM CW2.[USER];

SELECT * FROM CW2.ACTIVITY;

SELECT * FROM CW2.USER_ACTIVITY;

SELECT * FROM CW2.TRAIL;

SELECT * FROM CW2.USER_TRAIL;

SELECT * FROM CW2.USER_LOG;