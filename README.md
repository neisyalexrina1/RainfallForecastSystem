# Precipitation Assignment - Rainfall Web System

Dự án Java Web Application Quản lý lượng mưa và cảnh báo ngập lụt.

## Công nghệ sử dụng
- **Backend**: Java Servlet, JSP, JSTL
- **Framework**: Hibernate ORM / JPA
- **Database**: SQL Server (Localhost)
- **Deployment**: Tomcat 10.1, Java 11 (Chạy Local)
- **Tooling**: Maven

## Hướng dẫn kết nối Database (SQL Server Local)
Dự án sử dụng SQL Server Local. Thông số kết nối đã được thiết lập sẵn trong `src/main/resources/META-INF/persistence.xml`. Bạn cần tạo một cơ sở dữ liệu tên `RainfallForecastDB` trong SQL Server của máy tính, với username là `sa` và password là `12345`.

## Cấu trúc thư mục chính
- `src/main/java`: Mã nguồn Java (Controller, Service, DAO, Model/Entities)
- `src/main/webapp`: Tài nguyên Frontend (JSP, CSS, script, assets) và file `WEB-INF/web.xml`
