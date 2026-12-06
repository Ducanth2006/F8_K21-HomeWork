> Yêu cầu: đã cài Git, Docker Desktop và Docker Compose (lệnh `docker compose`). Các lệnh dưới đây chạy trong thư mục `BaiTapBuoi36`.

1. Clone repository và chuyển vào thư mục bài tập:

   ```powershell
   git clone <URL-repository>
   cd K21Be/BaiTapBuoi36
   ```

2. Tạo file biến môi trường từ mẫu:

   ```powershell
   Copy-Item .env.example .env
   ```

3. Mở `.env`, điền mật khẩu root và thông tin người dùng MySQL (không để trống):

   ```dotenv
   MYSQL_ROOT_PASSWORD=thay-bang-mat-khau-root
   MYSQL_DATABASE=shop_db
   MYSQL_USER=ducanh
   MYSQL_PASSWORD=thay-bang-mat-khau-nguoi-dung
   ```

   `.env` được loại khỏi Git bởi `.gitignore`; không commit mật khẩu thật. `MYSQL_DATABASE` nên giữ là `shop_db`, như cấu hình Compose.

4. Khởi động MySQL ở chế độ nền:

   ```powershell
   docker compose up -d
   ```

   Lần đầu Docker tải image `mysql:8.0`. File `init/01_schema_and_seed.sql` sẽ tự tạo database, bảng và dữ liệu mẫu khi volume dữ liệu được khởi tạo lần đầu.

5. Chờ MySQL healthy rồi xác nhận trạng thái:

   ```powershell
   docker compose ps
   ```

   Cột `STATUS` của `shop-mysql` cần hiển thị `Up ... (healthy)`. MySQL được ánh xạ ra máy host tại `127.0.0.1:3307` (cổng trong container là `3306`).

6. Kết nối bằng MySQL CLI trong container (thay `ducanh` bằng giá trị `MYSQL_USER` đã đặt ở `.env`):

   ```powershell
   docker exec -it shop-mysql mysql -u ducanh -p --default-character-set=utf8mb4 shop_db
   ```

   Nhập `MYSQL_PASSWORD` khi được hỏi. Có thể kiểm tra kết nối và dữ liệu khởi tạo bằng:

   ```sql
   SELECT DATABASE();
   SELECT COUNT(*) AS so_khach_hang FROM Customers;
   SELECT FullName FROM Customers;
   ```

   Kết quả mong đợi: database `shop_db`, số khách hàng là `5` và truy vấn tên trả về 5 dòng. Thoát CLI bằng `exit;`.

## Kết quả xác nhận môi trường

### `docker compose ps`

![Ảnh chụp kết quả docker compose ps — container MySQL healthy](./docker-compose-ps.png)

### Kiểm tra kết nối MySQL (mục 0.3)

![Ảnh chụp kết nối MySQL và kết quả truy vấn kiểm tra mục 0.3](./0.3.jpg)

## Dừng môi trường

```powershell
docker compose down
```

Lệnh trên giữ lại dữ liệu trong volume `mysql_data`. Nếu cần xóa cả dữ liệu đã lưu, dùng `docker compose down -v` (thao tác này xóa volume).
