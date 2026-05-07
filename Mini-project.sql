DROP DATABASE IF EXISTS SocialNetworkDB;
CREATE DATABASE SocialNetworkDB;
USE SocialNetworkDB;

CREATE TABLE Users (
    UserID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Posts (
    PostID INT AUTO_INCREMENT PRIMARY KEY,
    UserID INT,
    Content TEXT NOT NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
);


CREATE TABLE Comments (
    CommentID INT AUTO_INCREMENT PRIMARY KEY,
    PostID INT,
    UserID INT,
    Content TEXT NOT NULL,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE,
	FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
);

CREATE TABLE Friends (
    UserID INT,
    FriendID INT,
    Status VARCHAR(20),
    PRIMARY KEY (UserID, FriendID),
	FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
	FOREIGN KEY (FriendID) REFERENCES Users(UserID) ON DELETE CASCADE
);

CREATE TABLE Likes (
    UserID INT,
    PostID INT,
	PRIMARY KEY (UserID, PostID),
	FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
	FOREIGN KEY (PostID) REFERENCES Posts(PostID) ON DELETE CASCADE
);

INSERT INTO Users (Username, Password, Email)
VALUES
	('alice', '123456', 'alice@gmail.com'),
	('bob', '123456', 'bob@gmail.com'),
	('charlie', '123456', 'charlie@gmail.com'),
	('david', '123456', 'david@gmail.com');

INSERT INTO Posts (UserID, Content)
VALUES
	(1, 'Hello everyone'),
	(2, 'Learning SQL today'),
	(3, 'My first social network post');

INSERT INTO Comments (PostID, UserID, Content)
VALUES
	(1, 2, 'Nice post'),
	(1, 3, 'Great'),
	(2, 1, 'Good luck');
	
INSERT INTO Likes (UserID, PostID)
VALUES
	(2, 1),
	(3, 1),
	(1, 2);

INSERT INTO Friends (UserID, FriendID, Status)
VALUES
	(1, 2, 'accepted'),
	(1, 3, 'pending'),
	(2, 3, 'accepted');

-- REQ-01: Hiển thị hồ sơ người dùng an toàn
CREATE VIEW vw_UserInfo AS (
    SELECT UserID, Username, Email, CreatedAt
    FROM Users
);
SELECT *
FROM vw_UserInfo;

-- REQ-02: Báo cáo tương tác bài viết
CREATE VIEW vw_PostStatistics AS (
    SELECT p.PostID, p.Content, u.Username, COUNT(DISTINCT l.UserID) AS TotalLikes, COUNT(DISTINCT c.CommentID) AS TotalComments
	FROM Posts p
	JOIN Users u
    ON p.UserID = u.UserID
    LEFT JOIN Likes l
    ON p.PostID = l.PostID
    LEFT JOIN Comments c
    ON p.PostID = c.PostID
    GROUP BY p.PostID, p.Content, u.Username
);
SELECT *
FROM vw_PostStatistics;

-- REQ-03: Đăng ký người dùng mới
DELIMITER //
CREATE PROCEDURE sp_AddUser (
    IN varUsername VARCHAR(50),
    IN varPassword VARCHAR(255),
    IN varEmail VARCHAR(100),
    OUT outMessage VARCHAR(255)
)
BEGIN
    DECLARE totalEmail INT;
    SELECT COUNT(*)
    INTO totalEmail
    FROM Users
    WHERE Email = varEmail;
    
    IF totalEmail > 0 THEN
        SET outMessage = 'Email đã được sử dụng';
    ELSE
        INSERT INTO Users (Username, Password, Email)
        VALUES (varUsername, varPassword, varEmail);
        SET outMessage = 'Đăng ký thành công';
    END IF;
END
// DELIMITER ;

CALL sp_AddUser('eva', '123456', 'eva@gmail.com', @message);
SELECT @message;

-- REQ-04: Đăng bài viết mới
DELIMITER //
CREATE PROCEDURE sp_AddPost (
    IN varUserID INT,
    IN varContent TEXT,
    OUT outPostID INT
)
BEGIN
    INSERT INTO Posts(UserID, Content)
    VALUES(varUserID, varContent);
    SET outPostID = LAST_INSERT_ID();
END
// DELIMITER ;

CALL sp_AddPost(1, 'New post from Alice', @newPostID);
SELECT @newPostID;

-- REQ-06: Tối ưu hóa Newsfeed
CREATE INDEX idx_post_created_at ON Posts(CreatedAt);

-- REQ-07: Sử dụng ON DELETE CASCADE trong các FOREIGN KEY
