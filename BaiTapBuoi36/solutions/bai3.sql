-- 3.1
-- dùng explain có type là all , key là null , row là '996805'
-- EXPLAIN ANALYZE: actual time = 15.9..234 ms, rows = 9, loops = 1
-- Tổng thời gian thực thi: 234 ms (0.234 giây)
-- Số dòng thực tế đã quét: 1000000
-- Phương thức truy cập: Full Table Scan
-- Cost là 100.538


-- 3.2
-- tạo composite index là CustomerID và OrderDate 
CREATE INDEX idx_customer_date
ON OrdersBig (CustomerID, OrderDate);
--  so sánh thấy type là Index range scan , tổng thời gian là 0.0812 ms, số dòng phải quét là 9 , cost là 4.31 hiệu quả hơn rất nhiều 




-- 3.3 
-- tạo covering index 
CREATE INDEX idx_covering_q1 
ON OrdersBig (CustomerID, OrderDate, TotalAmount);

--Covering Index  là một index chứa toàn bộ các cột mà một câu truy vấn cần dùng — bao gồm cả các cột ở mệnh đề SELECT, WHERE, GROUP BY, và ORDER BY.


-- 3.4
-- Có nên đặt OrderDate trc CustomerID trong index ko ?  
-- Index (OrderDate, CustomerID) kém hiệu quả hơn (CustomerID, OrderDate)
-- vì MySQL phải quét các đơn hàng trong khoảng ngày rồi lọc CustomerID.
-- Nên đặt cột so sánh bằng (=) trước cột so sánh khoảng (Range)
-- để thu hẹp phạm vi tìm kiếm và giảm số dòng cần quét.


-- 3.5
CREATE INDEX idx_ordersbig_orderdate ON OrdersBig(OrderDate);

-- Truy vấn 1
EXPLAIN
SELECT COUNT(*)
FROM OrdersBig
WHERE YEAR(OrderDate) = 2026 AND MONTH(OrderDate) = 6;

-- Truy vấn 2
EXPLAIN
SELECT COUNT(*)
FROM OrdersBig
WHERE OrderDate >= '2026-06-01'
  AND OrderDate < '2026-07-01';

-- Nhận xét:
-- Q1: Không có tính SARGable vì sử dụng YEAR(), MONTH()
-- trực tiếp trên cột OrderDate, khiến MySQL có thể phải quét toàn bộ index.

-- Q2: Có tính SARGable vì so sánh trực tiếp trên cột OrderDate,
-- cho phép MySQL sử dụng Index Range Scan để thu hẹp phạm vi tìm kiếm.

-- SARGable là điều kiện cho phép tận dụng index để tìm kiếm dữ liệu hiệu quả 
-- Kết luận: Q2 tối ưu hơn Q1.

-- 3.6 tác hại nhiều index trên một bảng đó là ảnh đến hiệu năng của các lệnh insert , update , delete do phải xử lý cả bên b-tree của index , ảnh hưởng đến dung lượng lưu trữ 