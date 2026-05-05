use test_bt;


CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);
-- chèn dữ liệu mẫu 
INSERT INTO Pharmacy_Inventory (Drug_Name, Batch_Number, Expiry_Date, Quantity)
VALUES
('Paracetamol', 'B001', '2026-12-31', 500),
('Paracetamol', 'B002', '2025-06-30', 300),
('Amoxicillin', 'A101', '2026-03-15', 200),
('Amoxicillin', 'A102', '2025-11-20', 150),
('Ibuprofen', 'I501', '2025-09-10', 400),
('Ibuprofen', 'I502', '2027-01-01', 600),
('Vitamin C', 'V001', '2025-05-01', 1000),
('Vitamin C', 'V002', '2026-08-15', 800),
('Metformin', 'M301', '2025-12-31', 250),
('Metformin', 'M302', '2026-07-20', 350);


-- Trường hợp 1: Nhiều Index đơn lẻ
CREATE INDEX idx_drugname ON Pharmacy_Inventory(Drug_Name);
CREATE INDEX idx_expirydate ON Pharmacy_Inventory(Expiry_Date);

-- Trường hợp 2: Composite Index
CREATE INDEX idx_drug_expiry ON Pharmacy_Inventory(Drug_Name, Expiry_Date);


-- Phân tích kỹ thuật với EXPLAIN
EXPLAIN SELECT * 
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
  AND Expiry_Date < '2026-12-31';
/*
Với Index đơn lẻ: EXPLAIN thường hiển thị index merge hoặc range scan → tốn nhiều tài nguyên.
Với Composite Index: EXPLAIN sẽ hiển thị ref hoặc range scan trên idx_drug_expiry → hiệu quả cao.
*/

-- Giải thích hiện tượng Index
SELECT * FROM Pharmacy_Inventory
WHERE Drug_Name LIKE '%tamol%';
/*
Khi dùng %keyword% ở đầu chuỗi, MySQL không thể tận dụng Index vì phải quét toàn bộ bảng (full table scan).
Index chỉ hoạt động nếu tìm kiếm có dạng LIKE 'keyword%' (chuỗi cố định ở đầu).
*/

-- Giải pháp khắc phục
CREATE FULLTEXT INDEX ft_drugname ON Pharmacy_Inventory(Drug_Name);

SELECT * FROM Pharmacy_Inventory
WHERE MATCH(Drug_Name) AGAINST('tamol');
