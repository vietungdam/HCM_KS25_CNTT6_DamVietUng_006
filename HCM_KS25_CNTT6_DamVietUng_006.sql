CREATE DATABASE academic_management_system;
USE  academic_management_system;

CREATE TABLE courses (
	course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(255) NOT NULL,
    course_code VARCHAR(128) NOT NULL UNIQUE,
    department VARCHAR(128) NOT NULL,
    creation_date Date 
);

CREATE TABLE students (
	student_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(128) NOT NULL,
    major VARCHAR(128) NOT NULL,
    phone_number VARCHAR(12) NOT NULL UNIQUE,
    gpa DECIMAL(2,1) check(  gpa BETWEEN 0.0 AND 4.0) DEFAULT 0
);

CREATE TABLE enrollments (
	enrollment_id VARCHAR(128) PRIMARY KEY,
    course_id INT  NOT NULL,
    student_id INT NOT NULL,
    enroll_time DATETIME NOT NULL,
    credits INT CHECK(credits >0),
    status ENUM('Pending', 'Completed', 'Dropped'),
    FOREIGN KEY (course_id) REFERENCES courses (course_id),
    FOREIGN KEY (student_id) REFERENCES students ( student_id)
);

CREATE TABLE enrollment_details (
	detail_id VARCHAR(128) PRIMARY KEY,
    enrollment_id VARCHAR(128) NOT NULL ,
    attendance_check TEXT NOT NULL,
    detail_date DATETIME DEFAULT(CURRENT_DATE),
    FOREIGN KEY (enrollment_id) REFERENCES enrollments (enrollment_id)
);

CREATE TABLE academic_logs (
	log_id VARCHAR(128)  PRIMARY KEY,
    detail_id VARCHAR(128)  NOT NULL,
    student_id INT NOT NULL,
    log_time DATETIME NOT NULL,
    NOTE TEXT ,
    FOREIGN KEY (detail_id) REFERENCES enrollment_details (detail_id),
    FOREIGN KEY (student_id) REFERENCES students (student_id)
);

INSERT INTO courses
VALUES ( 1, 'Lập trình Java ', 'JAVA01', 'CNTT', '2023-12-03'),
( 2, 'Cấu trúc dữ liệu ', 'DSA02', 'Khoa học máy tính', '1996-11-25'),
( 3, 'Cơ sở dữ liệu  ', 'SQL03', 'CNTT', '2001-07-08'),
( 4, 'Mạng máy tính ', 'NET04', 'Truyền thông', '1998-01-19'),
( 5, 'Trí tuệ nhân tạo ', 'AI05', 'Khoa học máy tính', '2000-09-30');

INSERT INTO students 
VALUES (1, 'Nguyễn Văn Hải', 'Hệ thống TT', '0931112223', 3.8 ),
(2, 'Trần Thu Hà', 'Kỹ Thuật PM', '0932223334', 4.0 ),
(3, 'Lê Quốc Tuấn ', 'An Toàn TT', '0933334445', 3.6 ),
(4, 'Phạm Minh Châu', 'Dữ liệu lớn', '0934445556', 3.9 ),
(5, 'Hoàng Gia Bảo', 'Kỹ Thuật PM', '0935556667', 3.7 );

INSERT INTO enrollments
VALUES ('7001', 1, 1, '2024-05-20 08:00:00', 3, 'Pending'),
('7002', 2, 2, '2024-05-20 09:30:00', 4, 'Completed'),
('7003', 3, 3, '2024-05-20 10:15:00', 3, 'Pending'),
('7004', 4, 5, '2024-05-20 07:00:00', 3, 'Completed'),
('7005', 5, 4, '2024-05-20 08:45:00', 4, 'Dropped');

INSERT INTO enrollment_details
VALUES ('8001','7002', 'ĐỦ điều kiện thi', '2024-05-20 10:00:00'),
('8002','7004', 'Vắng 1 buổi', '2024-05-21 08:00:00'),
('8003','7001', 'đang học', '2024-05-20 09:00:00'),
('8004','7003', 'Nghỉ phép', '2024-05-20 11:00:00'),
('8005','7005', 'Không đi học', '2024-05-21 09:00:00');

INSERT INTO academic_logs
VALUES ('1', '8003',1,'2024-05-20 09:05:00','bắt đầu lớp học'),
('2', '8001',2,'2024-05-20 09:05:00','bắt đầu lớp học'),
('3', '8004',3,'2024-05-20 09:05:00','bắt đầu lớp học'),
('4', '8002',5,'2024-05-21 09:05:00','bắt đầu lớp học'),
('5', '8005',4,'2024-05-21 09:05:00','bắt đầu lớp học');

-- cau 2 : UPDATE & DELETE
SET SQL_SAFE_UPDATES =0;
-- update
UPDATE enrollments e
JOIN courses c ON e.course_id = c.course_id
SET e.credits = e.credits + 1
WHERE e.status = 'Completed' AND YEAR(c.creation_date) < '2000';
-- delete
DELETE FROM academic_logs
WHERE log_time < '2024-05-20';
SET SQL_SAFE_UPDATES =1;

-- phan 3 truy van co ban
-- cau 1 liet ke thong tin sinh vien

SELECT full_name, major, gpa
FROM students
WHERE gpa > 3.8 AND major ='Kỹ Thuật PM';

-- cau 2 liet ke thong tin mon hoc
SELECT course_id ,course_name , course_code
FROM courses 
WHERE creation_date > '1998-01-01' AND creation_date < '2001-12-31' AND course_code LIKE 'A%';
-- cau 3 liet ke ban ghi dang ky hoc
SELECT enrollment_id, enroll_time, credits 
FROM enrollments 
ORDER BY credits DESC LIMIT 2 OFFSET 2;

-- phan 4 truy van nang cao
-- cau 1 liet ke thong tin xu ly hoc vu
SELECT c.course_name , s.full_name , s.major, e.credits, e.enroll_time
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id ;

-- cau 2 liet ke thong tin sinh vien co tong so tin chi lon hon 120
SELECT s.full_name , SUM(e.credits) AS total_credits
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
WHERE e.status = 'Completed'
GROUP BY s.full_name
HAVING SUM(e.credits) > 120;

-- cau 3 thong tin sinh vien gpa cao nhat
select student_id, full_name, gpa
FROM students
ORDER BY gpa DESC LIMIT 1;

-- phan 5
-- cau 1 tao chi muc
CREATE INDEX in_dex_status_credits ON enrollments (status, credits);
-- cau 2 VIEW
CREATE VIEW display_student AS 
SELECT s.full_name, COUNT(c.course_id) AS total_course ,  SUM(e.credits) AS total_credits
FROM enrollments e
JOIN students s ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id 
WHERE e.status <> 'Dropped'
GROUP BY s.full_name  
HAVING total_course AND total_credits;

-- phan 6 
-- cau 1
DELIMITER //
CREATE TRIGGER tg_after_update_enrollments
AFTER UPDATE ON enrollments
FOR EACH ROW
BEGIN
	IF NEW.status='Completed' THEN
    INSERT INTO academic_logs 
    VALUES (MAX(log_id) + 1 ,detail_id,NEW.student_id, 'Course completed', NOW()) ;
    END IF;
END //
DELIMITER ;

-- cau 2 
DELIMITER //
CREATE TRIGGER tg_after_insert_enrollments
AFTER INSERT ON enrollments
FOR EACH ROW 
BEGIN
	 IF NEW.status='Completed' THEN
     UPDATE students
     SET gpa = LEAST(gpa + 0.1, 4.0 )
     WHERE student_id = NEW.student_id;
     END IF;
END//
DELIMITER ;

    