CREATE DATABASE IF NOT EXISTS ANIEI;

CREATE TABLE IF NOT EXISTS users
(
    userID    int        NOT NULL AUTO_INCREMENT PRIMARY KEY,
    userKey   text       NOT NULL,
    name      text       NOT NULL,
    email     text       NOT NULL,
    password  text       NOT NULL,
    role      TINYINT(1) NOT NULL,
    tempPW    TINYINT(1) NOT NULL,
    lastLogin DATETIME,
    active    TINYINT(1) NOT NULL
);

CREATE UNIQUE INDEX userKeyIndex on users (userKey(255));

CREATE TABLE IF NOT EXISTS events
(
    eventID   int  NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name      text NOT NULL,
    link      text NOT NULL,
    startDate DATE NOT NULL,
    endDate   DATE NOT NULL,
    place     text NOT NULL
);

CREATE TABLE IF NOT EXISTS attendees
(
    eventID     int        NOT NULL,
    attendeeID  text       NOT NULL,
    name        text       NOT NULL,
    lastname    text       NOT NULL,
    email       text       NOT NULL,
    institution text       NOT NULL,
    faculty     text       NOT NULL,
    charge      text       NOT NULL,
    attended    TINYINT(1) NOT NULL,
    approved    TINYINT(1) NOT NULL,
    paymentLink text
);

CREATE INDEX attendeesIndex on attendees (attendeeID(255));
CREATE INDEX approvedAttendeesIndex on attendees (approved);

CREATE TABLE IF NOT EXISTS attendeeDetails
(
    courseID   int        NOT NULL,
    attendeeID text       NOT NULL,
    attended   TINYINT(1) NOT NULL,
    PRIMARY KEY (courseID, attendeeID(255))
);

CREATE TABLE IF NOT EXISTS lectures
(
    lectureID   int        NOT NULL AUTO_INCREMENT PRIMARY KEY,
    eventID     int        NOT NULL,
    name        text       NOT NULL,
    lectureDate DATETIME   NOT NULL,
    attended    TINYINT(1) NOT NULL,
    approved    TINYINT(1) NOT NULL,
    paymentLink text       NOT NULL
);

CREATE UNIQUE INDEX lecturesIndex ON lectures (lectureID, eventID);
CREATE INDEX approvedLectureIndex ON lectures (approved);

CREATE TABLE IF NOT EXISTS lectureDetails
(
    lectureID  int NOT NULL,
    spearkerID int NOT NULL,
    PRIMARY KEY (lectureID, spearkerID)
);

CREATE TABLE IF NOT EXISTS speakers
(
    speakerID int  NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name      text NOT NULL,
    lastname  text NOT NULL,
    email     text NOT NULL
);

CREATE UNIQUE INDEX speakersIndex ON speakers (name(50), lastname(100));

CREATE TABLE IF NOT EXISTS courses
(
    courseID   int        NOT NULL AUTO_INCREMENT PRIMARY KEY,
    eventID    int        NOT NULL,
    name       text       NOT NULL,
    courseDate DATETIME DEFAULT NULL,
    attended   TINYINT(1) NOT NULL
);

CREATE UNIQUE INDEX coursesIndex ON courses (courseID, eventID);

CREATE TABLE IF NOT EXISTS courseDetails
(
    courseID  int NOT NULL,
    speakerID int NOT NULL,
    PRIMARY KEY (courseID, speakerID)
);

CREATE TABLE IF NOT EXISTS certificates
(
    eventID    int  NOT NULL PRIMARY KEY,
    header     text NOT NULL,
    name       text NOT NULL,
    reason     text NOT NULL,
    date       text NOT NULL,
    place      text NOT NULL,
    banner     text NOT NULL,
    signatureL text NOT NULL,
    signatureR text NOT NULL,
    logo       text NOT NULL,
    base       text NOT NULL
);

CREATE INDEX certificatesIndex on certificates (eventID);

CREATE TABLE IF NOT EXISTS certificateDetails
(
    eventID         int  NOT NULL,
    certificateType int  NOT NULL,
    description     text NOT NULL,
    PRIMARY KEY (eventID, certificateType)
);

CREATE TABLE IF NOT EXISTS organizers
(
    eventID     int        NOT NULL,
    organizerID text       NOT NULL,
    attended    TINYINT(1) NOT NULL,
    PRIMARY KEY (eventID, organizerID(255))
);

CREATE TABLE IF NOT EXISTS teacherdetails
(
    teacherID  text       NOT NULL,
    attendeeID text       NOT NULL,
    attended   TINYINT(1) NOT NULL,
    constraint teacherDetailIndex
        unique (teacherID(255), attendeeID(255))
);

/* Missing audit tables that need to be created */
CREATE TABLE IF NOT EXISTS attendance
(
    userID       int      NOT NULL,
    attendeeID   text     NOT NULL,
    registerDate DATETIME NOT NULL
);

CREATE INDEX attendanceIndex on attendance (userID, attendeeID(255));

CREATE TABLE IF NOT EXISTS attendedCourse
(
    userID       int      NOT NULL,
    attendeeID   text     NOT NULL,
    courseID     int      NOT NULL,
    registerDate DATETIME NOT NULL
);

CREATE INDEX attendedCourseIndex on attendedCourse (userID, courseID);

CREATE TABLE IF NOT EXISTS attendedLecture
(
    userID       int      NOT NULL,
    lectureID    int      NOT NULL,
    registerDate DATETIME NOT NULL
);

CREATE INDEX attendedLectureIndex on attendedLecture (userID, lectureID);

CREATE TABLE IF NOT EXISTS attendedCourseSpeaker
(
    userID       int      NOT NULL,
    courseID     int      NOT NULL,
    registerDate DATETIME NOT NULL
);

CREATE INDEX attendedCourseSpeakerIndex on attendedCourseSpeaker (userID, courseID);

CREATE TABLE IF NOT EXISTS attendedTeacher
(
    userID       int      NOT NULL,
    attendeeID   text     NOT NULL,
    registerDate DATETIME NOT NULL
);

CREATE TABLE IF NOT EXISTS eventEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX eventsEditsIndex on eventEdits (userID, field(16));

CREATE TABLE IF NOT EXISTS lectureEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX lectureEditsIndex on lectureEdits (userID, field(16));

CREATE TABLE IF NOT EXISTS courseEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX courseEditsIndex on courseEdits (userID, field(16));

CREATE TABLE IF NOT EXISTS attendeeEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX attendeeEditsIndex on attendeeEdits (userID, field(16));

CREATE TABLE IF NOT EXISTS speakerEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX speakerEditsIndex on speakerEdits (userID, field(16));

CREATE TABLE IF NOT EXISTS userEdits
(
    userID   int      NOT NULL,
    field    text     NOT NULL,
    oldValue text     NOT NULL,
    newValue text     NOT NULL,
    editDate DATETIME NOT NULL
);

CREATE INDEX userEditsIndex on userEdits (userID, field(16));


CREATE TABLE IF NOT EXISTS certificateEdits
(
    userID        int      NOT NULL,
    certificateID int      NOT NULL,
    field         text     NOT NULL,
    oldValue      text     NOT NULL,
    newValue      text     NOT NULL,
    editDate      DATETIME NOT NULL
);

CREATE INDEX certificateEditsIndex on certificateEdits (userID, field(16));

/* Triggers for audit logging */
DELIMITER //

CREATE TRIGGER logEventEdits
    AFTER UPDATE
    ON events
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.link <> OLD.link THEN
        INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'link', OLD.link, NEW.link, NOW());
    END IF;
    IF NEW.startDate <> OLD.startDate THEN
        INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'startDate', OLD.startDate, NEW.startDate, NOW());
    END IF;
    IF NEW.endDate <> OLD.endDate THEN
        INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'endDate', OLD.endDate, NEW.endDate, NOW());
    END IF;
    IF NEW.place <> OLD.place THEN
        INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'place', OLD.place, NEW.place, NOW());
    END IF;
END //

CREATE TRIGGER logLectureEdits
    AFTER UPDATE
    ON lectures
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.lectureDate <> OLD.lectureDate THEN
        INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'lectureDate', OLD.lectureDate, NEW.lectureDate, NOW());
    END IF;
    IF NEW.approved <> OLD.approved THEN
        INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'approved', OLD.approved, NEW.approved, NOW());
    END IF;
    IF NEW.paymentLink <> OLD.paymentLink THEN
        INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'paymentLink', OLD.paymentLink, NEW.paymentLink, NOW());
    END IF;
    IF NEW.eventID <> OLD.eventID THEN
        INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'eventID', OLD.eventID, NEW.eventID, NOW());
    END IF;
END //

CREATE TRIGGER logCourseEdits
    AFTER UPDATE
    ON courses
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO courseEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.courseDate <> OLD.courseDate THEN
        INSERT INTO courseEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'courseDate', OLD.courseDate, NEW.courseDate, NOW());
    END IF;
    IF NEW.eventID <> OLD.eventID THEN
        INSERT INTO courseEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'eventID', OLD.eventID, NEW.eventID, NOW());
    END IF;
END //

CREATE TRIGGER logAttendeeEdits
    AFTER UPDATE
    ON attendees
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.lastname <> OLD.lastname THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'lastname', OLD.lastname, NEW.lastname, NOW());
    END IF;
    IF NEW.email <> OLD.email THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'email', OLD.email, NEW.email, NOW());
    END IF;
    IF NEW.institution <> OLD.institution THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'institution', OLD.institution, NEW.institution, NOW());
    END IF;
    IF NEW.faculty <> OLD.faculty THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'faculty', OLD.faculty, NEW.faculty, NOW());
    END IF;
    IF NEW.charge <> OLD.charge THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'charge', OLD.charge, NEW.charge, NOW());
    END IF;
    IF NEW.approved <> OLD.approved THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'approved', OLD.approved, NEW.approved, NOW());
    END IF;
    IF NEW.paymentLink <> OLD.paymentLink THEN
        INSERT INTO attendeeEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'paymentLink', OLD.paymentLink, NEW.paymentLink, NOW());
    END IF;
END //

CREATE TRIGGER logSpeakerEdits
    AFTER UPDATE
    ON speakers
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO speakerEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.lastname <> OLD.lastname THEN
        INSERT INTO speakerEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'lastname', OLD.lastname, NEW.lastname, NOW());
    END IF;
    IF NEW.email <> OLD.email THEN
        INSERT INTO speakerEdits (userID, field, oldValue, newValue, editDate)
        VALUES (@userID, 'email', OLD.email, NEW.email, NOW());
    END IF;
END //

CREATE TRIGGER logTeacherAttendance
    AFTER UPDATE
    ON teacherdetails
    FOR EACH ROW
BEGIN
    IF NEW.attended <> OLD.attended THEN
        INSERT INTO attendedTeacher (userID, attendeeID, registerDate)
        VALUES (@userID, NEW.attendeeID, NOW());
    END IF;
END //

CREATE TRIGGER logUserEdits
    AFTER UPDATE
    ON users
    FOR EACH ROW
BEGIN
    IF NEW.name <> OLD.name THEN
        INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
        VALUES (NEW.userID, 'name', OLD.name, NEW.name, NOW());
    END IF;
    IF NEW.email <> OLD.email THEN
        INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
        VALUES (NEW.userID, 'email', OLD.email, NEW.email, NOW());
    END IF;
    IF NEW.password <> OLD.password THEN
        INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
        VALUES (NEW.userID, 'password', OLD.password, NEW.password, NOW());
    END IF;
    IF NEW.role <> OLD.role THEN
        INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
        VALUES (NEW.userID, 'role', OLD.role, NEW.role, NOW());
    END IF;
    IF NEW.active <> OLD.active THEN
        INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
        VALUES (NEW.userID, 'active', OLD.active, NEW.active, NOW());
    END IF;
END //

CREATE TRIGGER logCertificateEdits
    AFTER UPDATE
    ON certificates
    FOR EACH ROW
BEGIN
    DECLARE userId_val INT;
    SET userId_val = IFNULL(@userID, 0);

    IF (NEW.header <> OLD.header) OR (NEW.header IS NULL AND OLD.header IS NOT NULL) OR
       (NEW.header IS NOT NULL AND OLD.header IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'header', OLD.header, NEW.header, NOW());
    END IF;

    IF (NEW.name <> OLD.name) OR (NEW.name IS NULL AND OLD.name IS NOT NULL) OR
       (NEW.name IS NOT NULL AND OLD.name IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'name', OLD.name, NEW.name, NOW());
    END IF;

    IF (NEW.reason <> OLD.reason) OR (NEW.reason IS NULL AND OLD.reason IS NOT NULL) OR
       (NEW.reason IS NOT NULL AND OLD.reason IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'reason', OLD.reason, NEW.reason, NOW());
    END IF;

    IF (NEW.date <> OLD.date) OR (NEW.date IS NULL AND OLD.date IS NOT NULL) OR
       (NEW.date IS NOT NULL AND OLD.date IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'date', OLD.date, NEW.date, NOW());
    END IF;

    IF (NEW.place <> OLD.place) OR (NEW.place IS NULL AND OLD.place IS NOT NULL) OR
       (NEW.place IS NOT NULL AND OLD.place IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'place', OLD.place, NEW.place, NOW());
    END IF;

    IF (NEW.banner <> OLD.banner) OR (NEW.banner IS NULL AND OLD.banner IS NOT NULL) OR
       (NEW.banner IS NOT NULL AND OLD.banner IS NULL) THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (userId_val, NEW.eventID, 'banner', OLD.banner, NEW.banner, NOW());
    END IF;
END //

CREATE TRIGGER logCertificateDetailsEdits
    AFTER UPDATE
    ON certificateDetails
    FOR EACH ROW
BEGIN
    IF NEW.description <> OLD.description THEN
        INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
        VALUES (@userID, NEW.eventID, 'description', OLD.description, NEW.description, NOW());
    END IF;
END //

CREATE TRIGGER logEventCreation
    AFTER INSERT
    ON events
    FOR EACH ROW
BEGIN
    INSERT INTO eventEdits (userID, field, oldValue, newValue, editDate)
    VALUES (@userID, 'eventID', 'NEW_EVENT', NEW.eventID, NOW());
END //

CREATE TRIGGER logLectureCreation
    AFTER INSERT
    ON lectures
    FOR EACH ROW
BEGIN
    INSERT INTO lectureEdits (userID, field, oldValue, newValue, editDate)
    VALUES (@userID, 'lectureID', 'NEW_LECTURE', NEW.lectureID, NOW());
END //

CREATE TRIGGER logCourseCreation
    AFTER INSERT
    ON courses
    FOR EACH ROW
BEGIN
    INSERT INTO courseEdits (userID, field, oldValue, newValue, editDate)
    VALUES (@userID, 'courseID', 'NEW_COURSE', NEW.courseID, NOW());
END //

CREATE TRIGGER logSpeakerCreation
    AFTER INSERT
    ON speakers
    FOR EACH ROW
BEGIN
    INSERT INTO speakerEdits (userID, field, oldValue, newValue, editDate)
    VALUES (@userID, 'speakerID', 'NEW_SPEAKER', NEW.speakerID, NOW());
END //

CREATE TRIGGER logUserCreation
    AFTER INSERT
    ON users
    FOR EACH ROW
BEGIN
    INSERT INTO userEdits (userID, field, oldValue, newValue, editDate)
    VALUES (@userID, 'email', 'NEW_USER', NEW.email, NOW());
END //

CREATE TRIGGER logCertificateCreation
    AFTER INSERT
    ON certificates
    FOR EACH ROW
BEGIN
    INSERT INTO certificateEdits (userID, certificateID, field, oldValue, newValue, editDate)
    VALUES (@userID, NEW.eventID, 'eventID', 'NEW_CERTIFICATE', NEW.eventID, NOW());
END //

CREATE TRIGGER logGeneralAttendance
    AFTER UPDATE
    ON attendees
    FOR EACH ROW
BEGIN
    IF NEW.attended <> OLD.attended THEN
        INSERT INTO attendance (userID, attendeeID, registerDate)
        VALUES (@userID, NEW.attendeeID, NOW());
    END IF;
END //

CREATE TRIGGER logAttendedCourse
    AFTER UPDATE
    ON attendeeDetails
    FOR EACH ROW
BEGIN
    IF NEW.attended <> OLD.attended THEN
        INSERT INTO attendedCourse (userID, attendeeID, courseID, registerDate)
        VALUES (@userID, NEW.attendeeID, OLD.courseID, NOW());
    END IF;
END //

CREATE TRIGGER logLectureAttendance
    AFTER UPDATE
    ON lectures
    FOR EACH ROW
BEGIN
    IF NEW.attended <> OLD.attended THEN
        INSERT INTO attendedLecture (userID, lectureID, registerDate)
        VALUES (@userID, NEW.lectureID, NOW());
    END IF;
END //

CREATE TRIGGER logCourseAttendance
    AFTER UPDATE
    ON courses
    FOR EACH ROW
BEGIN
    IF NEW.attended <> OLD.attended THEN
        INSERT INTO attendedCourseSpeaker (userID, courseID, registerDate)
        VALUES (@userID, OLD.courseID, NOW());
    END IF;
END //

DELIMITER ;

/* Initial data setup */
SET @userID = 0;
INSERT INTO users (userID, userKey, name, email, password, role, tempPW, lastLogin, active)
VALUES (1, 'babf93437afbfd627036fffe6f3ed7ea', 'Platform Admin', 'MasterAdmin@dev.com',
        '$2b$12$F5Naa9gU9QRHabn3E4IJ.O5NyUFSqM.11vhMt2x2tu9BIBZq0yYSi', 0, 1, NULL, 1);
/* %UioGEZSHU/Nrb1> */
INSERT INTO users (userID, userKey, name, email, password, role, tempPW, lastLogin, active)
VALUES (2, '003f5b37fcd7a5408e4ca556011a835b', 'John Admin', 'admin@dev.com',
        '$2b$12$ikyBhbqBgZBPZcI8Ws1Dte.0C7jhZOAMIkyjHslyekHPnUrq4rmc2', 1, 1, NULL, 1);
/* Pj)/nD5n]l`)p=t} */