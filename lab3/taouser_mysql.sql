CREATE DATABASE IF NOT EXISTS school
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE school;

CREATE TABLE IF NOT EXISTS tbl_user (
    id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(100),
    password CHAR(64),
    email VARCHAR(100),
    address VARCHAR(100),
    PRIMARY KEY (id)
);

INSERT INTO tbl_user (id, username, password, email, address) VALUES
(1, 'dhgia', SHA2('123456',256), 'dhgia', 'HoChiMinhCity'),
(2, 'admin', SHA2('123456',256), 'admin@hce.edu.vn', 'HoChiMinh City'),
(3, 'user1', SHA2('123456',256), 'user1@hce.edu.vn', 'HoChiMinh City'),
(4, 'user2', SHA2('123456',256), 'user2@hce.du.vn', 'HoChiMinh City'),
(5, 'user3', SHA2('123456',256), 'user2@hce.du.vn', 'HoChiMinh City'),
(6, 'user4', SHA2('123456',256), 'user2@hce.du.vn', 'HoChiMinh City'),
(7, 'user5', SHA2('123456',256), 'user2@hce.du.vn', 'HoChiMinh City');

ALTER TABLE tbl_user AUTO_INCREMENT = 8;

CREATE TABLE IF NOT EXISTS records(  
    id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    stname VARCHAR(255),
    course VARCHAR(255),
    fee INT
);