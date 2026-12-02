# Bài làm DevOps – ShopLite

Họ tên: Mai Sơn Việt
Mã sinh viên:101113
Lớp:HCM-CNTT1-K24
Repository:https://github.com/VietIT2006/HCM_CNTT1_DevOps_DanhGiaNangLuc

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

- Pipeline kích hoạt bởi `push.tags: phat-hanh-*`, chạy test trước build, đăng nhập GHCR, đẩy image theo tên tag và `latest`, đồng thời truyền tag qua `APP_VERSION`.
- Tag `phat-hanh-1` thất bại ở bước test vì runner không thể thực thi `app/gradlew` (tệp chưa có quyền executable). Đã sửa mode thành `100755` trong commit `15c0ef2`; test và build của lần phát hành tiếp theo đều thành công.
- Tag `phat-hanh-2` chạy qua test và build nhưng bước push GHCR báo `denied: permission_denied: write_package`. Nguyên nhân là repository chưa có quyền ghi vào package. Đã thêm repository vào **Package settings > Manage Actions access** và đổi Role từ **Read** sang **Write**; workflow đã có `packages: write`.
- Kiểm chứng: tag `phat-hanh-3` trỏ tới commit trên `main`; GitHub Actions run `46827036820` thành công. Manifest GHCR của `phat-hanh-3` và `latest` đều trả HTTP 200 và cùng digest. Docker Engine đã pull và chạy thành công `docker run -e SPRING_PROFILES_ACTIVE=local -p 18080:8080 ghcr.io/vietit2006/shoplite-shop:phat-hanh-3`; `/api/version` trả `{"version":"phat-hanh-3"}` và `/actuator/health` trả HTTP 200.

### Nhật ký dùng AI

| # | Bạn hỏi AI điều gì | AI gợi ý gì | Bạn giữ / sửa / bỏ, vì sao |
|---|---|---|---|
| 1 | AI hỗ trợ kiểm tra cấu trúc Compose, Dockerfile và workflow; đề xuất cách dọn Git, sửa healthcheck, mạng, volume và phát hành GHCR | Giữ các cấu hình đã đối chiếu với yêu cầu đề; sửa lại mount Nginx, cổng shop 9090, điều kiện chờ DB và tên image; loại bỏ bất kỳ cấu hình không khớp đề | Giữ các thay đổi phù hợp rubric sau khi đối chiếu; sửa mount, cổng, điều kiện chờ DB và tên image theo cấu hình thực tế. Không áp dụng đề xuất không cần thiết hoặc không khớp đề; không dựng lại lịch sử P1 để giả lập mốc đã qua. |
| 2 | Vì sao release không đẩy được image lên GHCR sau khi test và build thành công? | Kiểm tra log Actions và quyền truy cập package; repository cần Role Write trong Actions access, đồng thời workflow cần `packages: write` | Giữ cách sửa quyền repository sang Write; xác nhận bằng run `phat-hanh-3` thành công và manifest GHCR trả HTTP 200. Chưa xác nhận `docker run` vì Docker Engine cục bộ chưa chạy. |

### Kiểm chứng Docker thực tế

- `docker compose -f junior/docker-compose.yml up -d --build`: `db`, `shop`, `web` đều khởi động; `db` và `shop` đều báo `healthy`.
- `curl http://localhost:8085/actuator/health`: HTTP 200, trạng thái `UP`, PostgreSQL `UP`.
- `curl http://localhost:8085/api/products`: HTTP 200.
- Tạo `DockerPersistenceTest` qua `POST /api/products`, sau đó `docker compose down` và `up -d`: sản phẩm vẫn còn trong danh sách. Volume `tk-db` giữ dữ liệu.
- `docker ps`: chỉ Nginx công bố cổng ra máy `8085`; `shop` và `db` không có port host.
- Ba container có restart policy `unless-stopped`; shop giới hạn bộ nhớ `268435456` byte (256 MB).
- Image local `shoplite-tk-shop:latest` có dung lượng 212.830.460 byte, khoảng 203 MB, dưới 300 MB.
- `curl http://localhost:8085/api/version`: HTTP 200, trả `{"version":"prod"}`.
- `POST /api/products` với dữ liệu rỗng và giá âm trả HTTP 400.
- Hai script Intern đã chạy hai lần thành công: `pg-tim-kiem` nhận kết nối PostgreSQL trên cổng `5436`, `web-static` mở cổng `8084`; mount Nginx trỏ trực tiếp đến `intern/site` và trang trả marker `SHOPLITE-TRANG-TINH`.
- Đã pull image public GHCR `ghcr.io/vietit2006/shoplite-shop:phat-hanh-3`, chạy tại cổng `18080` bằng profile `local`; `/api/version` trả đúng tag phát hành và health check trả HTTP 200.
