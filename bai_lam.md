# Bài làm DevOps – ShopLite

Họ tên:
Mã sinh viên:
Lớp:
Repository:

## Pha 1 (không dùng AI) – tự đánh dấu phần đã push trước mốc 1

- [x] 4.1.1 Git  - [x] 4.1.2 Nginx  - [x] 4.1.3 PostgreSQL
- [x] 4.2.1 Dockerfile  - [x] 4.2.2 docker-compose  - [x] 4.2.3 CI

## Pha 2 (được dùng AI)

### Báo cáo sự cố hệ thống junior/

| # | Hiện tượng (lỗi gì, xem ở đâu) | Nguyên nhân | Cách sửa | Kiểm chứng bằng lệnh nào |
|---|---|---|---|---|
| 1 | Compose junior không khởi động; dịch vụ web phụ thuộc `api` không tồn tại và proxy trỏ sai cổng 8080 | Tên dịch vụ web sai, cấu hình Nginx không khớp `SERVER_PORT=9090` | Đổi depends_on thành `shop`, proxy thành `shop:9090`, sửa mount cấu hình chuẩn | `docker compose -f junior/docker-compose.yml up -d --build`; `curl http://localhost:8085/api/products`; `curl http://localhost:8085/actuator/health` |
| 2 | DB chưa sẵn sàng hoặc thông tin CSDL sai | Compose khởi shop ngay khi container DB chạy, tên DB/user không đồng nhất | Dùng `depends_on.condition: service_healthy`, thêm healthcheck cho db/shop và đồng bộ biến môi trường `.env` | `docker compose -f junior/docker-compose.yml ps`; thử restart lần đầu trên volume trống |

### Pipeline phát hành (release.yml): lỗi đã sửa

- Pipeline dùng trigger release thay cho tag và không push image.
- Đã chuyển sang trigger `push.tags: phat-hanh-*`, chạy test trước build, login GHCR, push image theo tên tag và `latest`, truyền tag qua `APP_VERSION`.
- Kiểm chứng bằng: push tag `phat-hanh-1`, xem Actions xanh, sau đó `docker run -e SPRING_PROFILES_ACTIVE=local -p 8080:8080 ghcr.io/<tk>/shoplite-shop:phat-hanh-1`.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | AI hỗ trợ kiểm tra cấu trúc Compose, Dockerfile và workflow; đề xuất cách dọn Git, sửa healthcheck, mạng, volume và phát hành GHCR | Giữ các cấu hình đã đối chiếu với yêu cầu đề; sửa lại mount Nginx, cổng shop 9090, điều kiện chờ DB và tên image; loại bỏ bất kỳ cấu hình không khớp đề |  |
