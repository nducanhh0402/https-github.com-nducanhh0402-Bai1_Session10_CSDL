-- BƯỚC 0: Làm sạch môi trường (Xóa nếu đã tồn tại)
DROP VIEW IF EXISTS Reception_Patient_View;
DROP TABLE IF EXISTS Patients;

-- ==============================================================
-- BƯỚC 1: THIẾT KẾ BẢNG GỐC (DATABASE LAYER)
-- ==============================================================
-- Bảng này chứa toàn bộ thông tin, bao gồm cả dữ liệu nhạy cảm.
CREATE TABLE Patients (
    Patient_ID INT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    Room_Number INT,
    HIV_Status VARCHAR(50),          -- Thông tin nhạy cảm
    Mental_Health_History VARCHAR(255) -- Thông tin nhạy cảm
);

-- Chèn dữ liệu mẫu theo yêu cầu
INSERT INTO Patients (Patient_ID, Full_Name, Age, Room_Number, HIV_Status, Mental_Health_History)
VALUES
(1, 'Minh Thu', 30, 101, 'Negative', 'None'),
(2, 'Hồng Vân', 40, 102, 'Positive', 'Anxiety'),
(3, 'Cao Cường', 25, 103, 'Negative', 'None');

-- ==============================================================
-- BƯỚC 2: TẠO VIEW BẢO MẬT (SECURITY LAYER)
-- ==============================================================
-- Nhiệm vụ: 
-- 1. Ẩn các cột HIV_Status và Mental_Health_History.
-- 2. Đảm bảo dữ liệu cập nhật qua View phải có Age > 0.
CREATE VIEW Reception_Patient_View AS
SELECT 
    Patient_ID, 
    Full_Name, 
    Age, 
    Room_Number
FROM Patients
WHERE Age > 0
WITH CHECK OPTION;

-- ==============================================================
-- BƯỚC 3: KIỂM THỬ VÀ XÁC MINH (TESTING)
-- ==============================================================

--- 3.1. Kiểm tra tính bảo mật: Nhân viên tiếp tân chỉ thấy thông tin cơ bản
SELECT * FROM Reception_Patient_View;

--- 3.2. Kiểm tra tính toàn vẹn: Cập nhật tuổi HỢP LỆ (> 0)
-- Kết quả mong đợi: Thành công
UPDATE Reception_Patient_View
SET Age = 31
WHERE Patient_ID = 1;

--- 3.3. Kiểm tra tính bảo mật: Thử truy cập cột bị ẩn qua View
-- Kết quả mong đợi: Lỗi (Column 'HIV_Status' not found)
-- SELECT HIV_Status FROM Reception_Patient_View; 

--- 3.4. Kiểm tra chốt chặn bảo vệ: Cập nhật tuổi KHÔNG HỢP LỆ (< 0)
-- Kết quả mong đợi: Lỗi (CHECK OPTION failed) vì vi phạm điều kiện Age > 0
UPDATE Reception_Patient_View
SET Age = -5
WHERE Patient_ID = 2;

-- ==============================================================
-- BƯỚC 4: XEM KẾT QUẢ CUỐI CÙNG
-- ==============================================================
SELECT 'Dữ liệu sau khi kiểm thử:' AS Note;
SELECT * FROM Reception_Patient_View;