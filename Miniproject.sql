CREATE DATABASE btth_ss12;
USE btth_ss12;


CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);


CREATE TABLE IF NOT EXISTS friends (
    friendship_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id1 INT NOT NULL,
    user_id2 INT NOT NULL,
    status ENUM('pending', 'accepted', 'declined') DEFAULT 'pending',
    FOREIGN KEY (user_id1) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id2) REFERENCES users(user_id) ON DELETE CASCADE
);




-- Chức năng 1:
CREATE OR REPLACE VIEW view_user_info AS
SELECT user_id, username, email, created_at
FROM users;

-- Chức năng 2 
CREATE OR REPLACE VIEW view_post_statistics AS
SELECT 
    p.post_id,
    p.content,
    u.username,
    p.created_at,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments
FROM posts p
INNER JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY p.post_id, p.content, u.username, p.created_at;



DELIMITER //

-- Chức năng 3
CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    DECLARE v_email_count INT;
    
 
    SELECT COUNT(*) INTO v_email_count FROM users WHERE email = p_email;
    
    IF v_email_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email đã được sử dụng';
    ELSE
        INSERT INTO users (username, password, email) 
        VALUES (p_username, p_password, p_email);
    END IF;
END //

-- Chức năng 4
CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO posts (user_id, content) 
    VALUES (p_user_id, p_content);
    
 
    SET p_new_post_id = LAST_INSERT_ID();
END //

-- Chức năng 5:
CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT 
        u.user_id, 
        u.username, 
        u.email 
    FROM friends f

    JOIN users u ON (u.user_id = f.user_id1 OR u.user_id = f.user_id2) AND u.user_id != p_user_id
    WHERE (f.user_id1 = p_user_id OR f.user_id2 = p_user_id)
      AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;

INSERT INTO users (username, password, email) VALUES
('nguyenvana', 'hashed_pass_1', 'a@gmail.com'),
('tranvanb', 'hashed_pass_2', 'b@gmail.com'),
('lethic', 'hashed_pass_3', 'c@gmail.com');


INSERT INTO posts (user_id, content, is_deleted) VALUES
(1, 'Hôm nay thời tiết thật đẹp!', FALSE),
(2, 'Đang học SQL cơ bản.', FALSE),
(3, 'Ai đi uống cafe không?', FALSE),
(1, 'Bài viết này đã bị xóa do vi phạm', TRUE);


INSERT INTO likes (post_id, user_id) VALUES
(1, 2), 
(1, 3), 
(2, 1); 


INSERT INTO comments (post_id, user_id, content) VALUES
(1, 2, 'Công nhận nha!'),
(1, 3, 'Cho đi chơi ké với'),
(2, 1, 'Cố lên bạn ơi!');

INSERT INTO friends (user_id1, user_id2, status) VALUES
(1, 2, 'accepted'), 
(2, 3, 'accepted'), 
(1, 3, 'pending');  