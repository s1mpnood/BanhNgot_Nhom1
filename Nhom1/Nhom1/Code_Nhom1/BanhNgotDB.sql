CREATE DATABASE BanhNgotDB;
GO

USE BanhNgotDB;
GO

CREATE TABLE dbo.DanhMuc (
    MaDanhMuc     VARCHAR(20) PRIMARY KEY,
    Ten           NVARCHAR(100) NOT NULL UNIQUE,
    MoTa          NVARCHAR(255) NULL,
    TrangThai     BIT NOT NULL 
        CONSTRAINT DF_DanhMuc_TrangThai DEFAULT(1)
);
GO

CREATE TABLE dbo.SanPham (
    MaSanPham     VARCHAR(30) PRIMARY KEY,
    Ten           NVARCHAR(150) NOT NULL,
    MaDanhMuc     VARCHAR(20) NOT NULL,
    GiaBan        DECIMAL(12,2) NOT NULL,
    DonViTinh     NVARCHAR(20) NOT NULL 
        CONSTRAINT DF_SanPham_DVT DEFAULT (N'cái'),
    TrangThai     NVARCHAR(20) NOT NULL 
        CONSTRAINT DF_SanPham_TrangThai DEFAULT (N'Đang bán'),
    MoTa          NVARCHAR(255) NULL,
    CONSTRAINT FK_SanPham_DanhMuc 
        FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc(MaDanhMuc),
    CONSTRAINT UQ_SanPham_MaDanhMuc_Ten UNIQUE (MaDanhMuc, Ten),
    CONSTRAINT CK_SanPham_TrangThai 
        CHECK (TrangThai IN (N'Đang bán', N'Ngừng bán'))
);
GO

CREATE TABLE dbo.KhachHang (
    MaKhachHang   VARCHAR(20) PRIMARY KEY,
    HoTen         NVARCHAR(100) NOT NULL,
    SDT           VARCHAR(15)  NOT NULL UNIQUE,
    Email         VARCHAR(100) NOT NULL UNIQUE,
    Loai          NVARCHAR(20) NOT NULL 
        CONSTRAINT DF_KhachHang_Loai DEFAULT (N'Le'),
    DiemTichLuy   INT NOT NULL 
        CONSTRAINT DF_KhachHang_Diem DEFAULT(0),
    CONSTRAINT CK_KhachHang_Loai 
        CHECK (Loai IN (N'Le', N'Si'))
);
GO

CREATE TABLE dbo.NhanVien (
    MaNhanVien    VARCHAR(20) PRIMARY KEY,
    HoTen         NVARCHAR(100) NOT NULL,
    SDT           VARCHAR(15)  NOT NULL UNIQUE,
    Email         VARCHAR(100) NOT NULL UNIQUE,
    ChucVu        NVARCHAR(30) NOT NULL,
    LuongCoBan    DECIMAL(12,2) NOT NULL,
    NgayVaoLam    DATE NOT NULL,
    TrangThai     BIT NOT NULL 
        CONSTRAINT DF_NhanVien_TrangThai DEFAULT(1)
);
GO

CREATE TABLE dbo.NhaCungCap (
    MaNhaCungCap  VARCHAR(20) PRIMARY KEY,
    Ten           NVARCHAR(150) NOT NULL UNIQUE,
    Email         VARCHAR(100) NOT NULL,
    SDT           VARCHAR(15)  NOT NULL,
    DiaChi        NVARCHAR(255) NOT NULL,
    TrangThai     BIT NOT NULL 
        CONSTRAINT DF_NCC_TrangThai DEFAULT(1)
);
GO

CREATE TABLE dbo.NguyenLieu (
    MaNguyenLieu  VARCHAR(30) PRIMARY KEY,
    Ten           NVARCHAR(100) NOT NULL,
    DonViTinh     NVARCHAR(20) NOT NULL,
    GiaNhap       DECIMAL(12,2) NOT NULL,
    TonKho        DECIMAL(12,3) NOT NULL 
        CONSTRAINT DF_NL_Ton DEFAULT(0)
);
GO

CREATE TABLE dbo.PhieuNhap (
    MaPhieu       VARCHAR(30) PRIMARY KEY,
    MaNhaCungCap  VARCHAR(20) NOT NULL,
    MaNhanVien    VARCHAR(20) NOT NULL,
    NgayNhap      DATE NOT NULL 
        CONSTRAINT DF_PN_Ngay DEFAULT (CAST(GETDATE() AS DATE)),
    TongTien      DECIMAL(14,2) NOT NULL,
    GhiChu        NVARCHAR(255) NULL,
    CONSTRAINT FK_PN_NCC 
        FOREIGN KEY (MaNhaCungCap) REFERENCES dbo.NhaCungCap(MaNhaCungCap),
    CONSTRAINT FK_PN_NV  
        FOREIGN KEY (MaNhanVien)   REFERENCES dbo.NhanVien(MaNhanVien)
);
GO

CREATE TABLE dbo.DonHang (
    MaDon         VARCHAR(30) PRIMARY KEY,
    MaKhachHang   VARCHAR(20) NOT NULL,
    MaNhanVien    VARCHAR(20) NOT NULL,
    NgayDat       DATETIME2 NOT NULL 
        CONSTRAINT DF_DH_Ngay DEFAULT (SYSDATETIME()),
    TrangThai     NVARCHAR(20) NOT NULL 
        CONSTRAINT DF_DH_TrangThai DEFAULT (N'Đã thanh toán'),
    TongTien      DECIMAL(14,2) NOT NULL,
    GhiChu        NVARCHAR(255) NULL,
    CONSTRAINT FK_DH_KH 
        FOREIGN KEY (MaKhachHang) REFERENCES dbo.KhachHang(MaKhachHang),
    CONSTRAINT FK_DH_NV 
        FOREIGN KEY (MaNhanVien)  REFERENCES dbo.NhanVien(MaNhanVien)
);
GO

CREATE TABLE dbo.CongThucChiTiet (
    MaSanPham     VARCHAR(30) NOT NULL,
    MaNguyenLieu  VARCHAR(30) NOT NULL,
    DinhLuong     DECIMAL(12,3) NOT NULL,
    PRIMARY KEY (MaSanPham, MaNguyenLieu),
    CONSTRAINT FK_CTCT_SP 
        FOREIGN KEY (MaSanPham)   REFERENCES dbo.SanPham(MaSanPham),
    CONSTRAINT FK_CTCT_NL 
        FOREIGN KEY (MaNguyenLieu) REFERENCES dbo.NguyenLieu(MaNguyenLieu),
    CONSTRAINT CK_CTCT_DinhLuong CHECK (DinhLuong > 0)
);
GO

CREATE TABLE dbo.ChiTietDonHang (
    MaDon         VARCHAR(30) NOT NULL,
    MaSanPham     VARCHAR(30) NOT NULL,
    SoLuong       INT NOT NULL,
    DonGia        DECIMAL(12,2) NOT NULL,
    GiamGia       DECIMAL(12,2) NOT NULL 
        CONSTRAINT DF_CTDH_GG DEFAULT(0),
    ThanhTien     AS (ROUND((SoLuong * DonGia) - GiamGia, 2)) PERSISTED,
    PRIMARY KEY (MaDon, MaSanPham),
    CONSTRAINT FK_CTDH_DH 
        FOREIGN KEY (MaDon)     REFERENCES dbo.DonHang(MaDon),
    CONSTRAINT FK_CTDH_SP 
        FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham),
    CONSTRAINT CK_CTDH_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTDH_DonGia  CHECK (DonGia >= 0),
    CONSTRAINT CK_CTDH_GiamGia CHECK (GiamGia >= 0)
);
GO

CREATE TABLE dbo.ChiTietPhieuNhap (
    MaPhieu       VARCHAR(30) NOT NULL,
    MaNguyenLieu  VARCHAR(30) NOT NULL,
    SoLuong       DECIMAL(12,3) NOT NULL,
    DonGia        DECIMAL(12,2) NOT NULL,
    ThanhTien     AS (ROUND(SoLuong * DonGia, 2)) PERSISTED,
    PRIMARY KEY (MaPhieu, MaNguyenLieu),
    CONSTRAINT FK_CTPN_PN 
        FOREIGN KEY (MaPhieu)      REFERENCES dbo.PhieuNhap(MaPhieu),
    CONSTRAINT FK_CTPN_NL 
        FOREIGN KEY (MaNguyenLieu) REFERENCES dbo.NguyenLieu(MaNguyenLieu),
    CONSTRAINT CK_CTPN_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTPN_DonGia  CHECK (DonGia >= 0)
);
GO

INSERT INTO dbo.DanhMuc (MaDanhMuc, Ten, MoTa) VALUES 
('DMC001', N'Bánh Mì', N'Nhóm sản phẩm bánh mì, các loại bánh mì truyền thống'),
('DMC002', N'Bánh Ngọt', N'Các loại bánh ngọt như bánh kem, bánh quy, bánh su kem'),
('DMC003', N'Bánh Sinh Nhật', N'Bánh sinh nhật cho các dịp lễ lớn'),
('DMC004', N'Bánh Quy', N'Các loại bánh quy nhân mứt, sô-cô-la'),
('DMC005', N'Bánh Kẹo', N'Các loại bánh kẹo dẻo, kẹo mút, kẹo dẻo trang trí'),
('DMC006', N'Bánh Chay', N'Nhóm các loại bánh chay, phù hợp cho người ăn kiêng'),
('DMC007', N'Bánh Đặc Sản', N'Bánh đặc sản địa phương, truyền thống, nổi tiếng'),
('DMC008', N'Bánh Cupcake', N'Các loại cupcake đa dạng về hình dáng và màu sắc'),
('DMC009', N'Bánh Âu', N'Các loại bánh Âu như bánh croissant, bánh mì baguette');

INSERT INTO dbo.SanPham (MaSanPham, Ten, MaDanhMuc, GiaBan, DonViTinh, TrangThai, MoTa) VALUES
('SP001', N'Bánh Mì Pháp', 'DMC001', 25000, N'cái', N'Đang bán', N'Bánh mì truyền thống Pháp, giòn thơm'),
('SP002', N'Bánh Ngọt Sô-Cô-La', 'DMC002', 30000, N'cái', N'Đang bán', N'Bánh ngọt phủ sô-cô-la, mềm mịn'),
('SP003', N'Bánh Sinh Nhật Kem Dâu', 'DMC003', 350000, N'cái', N'Đang bán', N'Bánh sinh nhật kem dâu tươi, thích hợp cho tiệc cưới'),
('SP004', N'Bánh Quy Socola', 'DMC004', 20000, N'cái', N'Đang bán', N'Bánh quy chocolate nhân mềm'),
('SP005', N'Kẹo Dẻo Dâu', 'DMC005', 15000, N'gói', N'Đang bán', N'Kẹo dẻo dâu, ngọt thanh, mềm mịn'),
('SP006', N'Bánh Chay Đậu Xanh', 'DMC006', 30000, N'cái', N'Đang bán', N'Bánh chay làm từ đậu xanh, không sử dụng trứng và sữa'),
('SP007', N'Bánh Bông Lan Bánh Kem', 'DMC002', 55000, N'cái', N'Đang bán', N'Bánh bông lan mềm mịn, phủ lớp kem thơm ngon'),
('SP008', N'Bánh Cupcake Trái Cây', 'DMC008', 35000, N'cái', N'Đang bán', N'Cupcake trang trí trái cây tươi, ngọt ngào và đầy màu sắc'),
('SP009', N'Bánh Croissant', 'DMC009', 45000, N'cái', N'Đang bán', N'Bánh croissant kiểu Pháp, giòn xốp, thơm lừng'),
('SP010', N'Bánh Đặc Sản Hội An', 'DMC007', 60000, N'cái', N'Đang bán', N'Bánh đặc sản Hội An, mang hương vị truyền thống dân tộc');

INSERT INTO dbo.KhachHang (MaKhachHang, HoTen, SDT, Email, Loai, DiemTichLuy) VALUES
('KH001', N'Nguyễn Thị Lan', '0912345678', 'lan.nguyen@gmail.com', N'Le', 100),
('KH002', N'Phạm Minh Tuấn', '0908765432', 'tuan.pham@yahoo.com', N'Le', 150),
('KH003', N'Hoàng Anh Tuấn', '0987654321', 'tuan.hoang@hotmail.com', N'Si', 200),
('KH004', N'Nguyễn Minh Châu', '0901122334', 'chau.nguyen@gmail.com', N'Le', 250),
('KH005', N'Lê Hoàng Anh', '0911223344', 'anh.le@gmail.com', N'Si', 300),
('KH006', N'Võ Thị Mai', '0982112233', 'mai.vo@gmail.com', N'Le', 50),
('KH007', N'Trần Quang Duy', '0903456789', 'duy.tran@outlook.com', N'Si', 180),
('KH008', N'Nguyễn Quốc Huy', '0912345679', 'huy.nguyen@gmail.com', N'Le', 120),
('KH009', N'Phan Thị Ngọc', '0904556677', 'ngoc.phan@gmail.com', N'Si', 130),
('KH010', N'Vũ Thị Bích', '0922233445', 'bich.vu@ymail.com', N'Le', 250),
('KH011', N'Nguyễn Tấn Phát', '0906667777', 'phat.nguyen@gmail.com', N'Si', 220),
('KH012', N'Phan Đăng Khoa', '0911222333', 'khoa.phan@hotmail.com', N'Le', 80),
('KH013', N'Trần Văn Tuấn', '0909991111', 'tuan.tran@yahoo.com', N'Si', 300),
('KH014', N'Lê Đăng Quang', '0912344555', 'quang.le@ymail.com', N'Le', 90),
('KH015', N'Hoàng Hữu Tiến', '0905677888', 'tien.hoang@outlook.com', N'Si', 110);

INSERT INTO dbo.NhanVien (MaNhanVien, HoTen, SDT, Email, ChucVu, LuongCoBan, NgayVaoLam, TrangThai) VALUES
('NV001', N'Nguyễn Văn An', '0905555555', 'a.nguyen@banhngot.com', N'Quản lý', 15000000, '2020-01-01', 1),
('NV002', N'Phan Thị Bông', '0906666666', 'b.phan@banhngot.com', N'Nhân viên bán hàng', 8000000, '2021-03-10', 1),
('NV003', N'Hoàng Trung Chính', '0917777777', 'c.hoang@banhngot.com', N'Nhân viên kế toán', 12000000, '2019-05-23', 1),
('NV004', N'Lê Minh Dự', '0928888888', 'd.le@banhngot.com', N'Nhân viên sản xuất', 7000000, '2022-07-15', 1),
('NV005', N'Vũ Quang Hà', '0909999999', 'h.vu@banhngot.com', N'Thợ sửa chữa', 9000000, '2023-02-01', 1),
('NV006', N'Nguyễn Thị Hồng', '0912345677', 'hong.nguyen@banhngot.com', N'Nhân viên quản lý kho', 9500000, '2020-08-20', 1),
('NV007', N'Phạm Minh Tuấn', '0908888888', 'tuan.pham@banhngot.com', N'Nhân viên vận chuyển', 8500000, '2021-06-15', 1),
('NV008', N'Vũ Thị Thanh', '0904433221', 'thanh.vu@banhngot.com', N'Nhân viên bán hàng', 8000000, '2022-11-01', 1),
('NV009', N'Nguyễn Quốc Bảo', '0912333445', 'bao.nguyen@banhngot.com', N'Nhân viên bán hàng', 8500000, '2021-02-10', 1),
('NV010', N'Lê Hoàng Nam', '0922333445', 'nam.le@banhngot.com', N'Nhân viên sản xuất', 7000000, '2022-04-12', 1),
('NV011', N'Võ Minh Hòa', '0918776543', 'hoa.vo@banhngot.com', N'Quản lý sản xuất', 13000000, '2021-01-01', 1),
('NV012', N'Phan Trần Minh', '0926555577', 'minh.phan@banhngot.com', N'Nhân viên vệ sinh', 6500000, '2022-12-01', 1),
('NV013', N'Trần Lê Thi', '0902233445', 'thi.tran@banhngot.com', N'Nhân viên kế toán', 10000000, '2023-05-10', 1),
('NV014', N'Hoàng Quốc Tuấn', '0903344556', 'tuan.hoang@banhngot.com', N'Nhân viên giao hàng', 8000000, '2021-11-18', 1),
('NV015', N'Nguyễn Lê Mai', '0918775432', 'mai.nguyen@banhngot.com', N'Nhân viên bán hàng', 9000000, '2023-03-05', 1);

INSERT INTO dbo.NhaCungCap (MaNhaCungCap, Ten, Email, SDT, DiaChi, TrangThai) VALUES
('NCC001', N'Kinh Đô (Mondelez)', 'contact@kinhdo.com', '0912456789', N'Quận 1, TP.HCM', 1),
('NCC002', N'Bibica', 'contact@bibica.com', '0919876543', N'Quận 2, TP.HCM', 1),
('NCC003', N'Orion', 'contact@orion.com', '0922334455', N'Quận 3, TP.HCM', 1),
('NCC004', N'Bánh Kẹo Đức Phát', 'contact@bkdp.com', '0901122334', N'Quận 4, TP.HCM', 1),
('NCC005', N'Bánh kẹo Á Châu', 'contact@abcbakery.com', '0909988776', N'Quận 5, TP.HCM', 1);

INSERT INTO dbo.NguyenLieu (MaNguyenLieu, Ten, DonViTinh, GiaNhap, TonKho) VALUES
('NL001', N'Bột Mì', N'kg', 30000, 1000),
('NL002', N'Đường Cát', N'kg', 25000, 500),
('NL003', N'Sô-Cô-La', N'kg', 350000, 200),
('NL004', N'Kem Tươi', N'kg', 400000, 300),
('NL005', N'Trứng Gà', N'cái', 10000, 1500),
('NL006', N'Bơ Nhạt', N'kg', 200000, 700),
('NL007', N'Mứt Dâu', N'kg', 150000, 300),
('NL008', N'Bột Nở', N'kg', 50000, 400),
('NL009', N'Vani', N'kg', 70000, 500),
('NL010', N'Nước Cốt Dừa', N'lít', 25000, 800);

INSERT INTO dbo.PhieuNhap (MaPhieu, MaNhaCungCap, MaNhanVien, NgayNhap, TongTien, GhiChu) VALUES
('PN001', 'NCC001', 'NV001', '2023-09-01', 1000000, N'Nhập hàng cho đợt khuyến mãi tháng 9'),
('PN002', 'NCC002', 'NV002', '2023-09-05', 800000, N'Nhập thêm nguyên liệu cho cửa hàng'),
('PN003', 'NCC003', 'NV003', '2023-09-10', 1200000, N'Nhập hàng cho các dịp lễ cuối năm'),
('PN004', 'NCC004', 'NV004', '2023-09-15', 500000, N'Nhập bánh kẹo cho dịp sinh nhật'),
('PN005', 'NCC005', 'NV005', '2023-09-20', 1500000, N'Nhập nguyên liệu sản xuất bánh mới');

INSERT INTO dbo.DonHang (MaDon, MaKhachHang, MaNhanVien, NgayDat, TrangThai, TongTien, GhiChu) VALUES
('DH001', 'KH001', 'NV001', '2023-09-22 08:00:00', N'Đã thanh toán', 350000, N'Toàn bộ đơn hàng đã thanh toán'),
('DH002', 'KH002', 'NV002', '2023-09-21 09:30:00', N'Đã thanh toán', 500000, N'Khách hàng đã thanh toán đầy đủ'),
('DH003', 'KH003', 'NV003', '2023-09-20 14:00:00', N'Chưa thanh toán', 1200000, N'Đơn hàng chưa thanh toán'),
('DH004', 'KH004', 'NV004', '2023-09-18 10:30:00', N'Đã thanh toán', 700000, N'Thanh toán qua thẻ tín dụng'),
('DH005', 'KH005', 'NV005', '2023-09-19 11:45:00', N'Chưa thanh toán', 800000, N'Khách đã đặt bánh sinh nhật');

INSERT INTO dbo.ChiTietDonHang (MaDon, MaSanPham, SoLuong, DonGia, GiamGia) VALUES
('DH001', 'SP003', 1, 350000, 0),
('DH002', 'SP007', 5, 55000, 25000),
('DH002', 'SP008', 5, 35000, 0),
('DH002', 'SP009', 2, 45000, 0),
('DH004', 'SP004', 10, 20000, 0),
('DH004', 'SP006', 10, 30000, 0),
('DH004', 'SP010', 3, 60000, 0);

INSERT INTO dbo.ChiTietPhieuNhap (MaPhieu, MaNguyenLieu, SoLuong, DonGia) VALUES
('PN001', 'NL001', 20, 30000),
('PN001', 'NL002', 16, 25000),
('PN002', 'NL003', 1.5, 350000),
('PN002', 'NL005', 27.5, 10000);

-- Hàm tính tổng tiền 
CREATE OR ALTER FUNCTION dbo.fn_TinhTongTien (@MaDon VARCHAR(30))
RETURNS DECIMAL(14,2)
AS
BEGIN
    DECLARE @Tong DECIMAL(14,2);
    
    SELECT @Tong = SUM(ThanhTien) -- Dùng cột ThanhTien có sẵn trong ChiTietDonHang
    FROM dbo.ChiTietDonHang
    WHERE MaDon = @MaDon;

    RETURN ISNULL(@Tong, 0);
END;
GO



-- Hàm đếm số đơn hàng đã thanh toán
CREATE FUNCTION dbo.udf_dem_don_da_thanh_toan()
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT COUNT(*) 
        FROM dbo.DonHang 
        WHERE TrangThai = N'Đã thanh toán'
    );
END;
GO

-- Hàm đếm số đơn hàng chưa thanh toán
CREATE FUNCTION dbo.udf_dem_don_chua_thanh_toan()
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT COUNT(*) 
        FROM dbo.DonHang 
        WHERE TrangThai = N'Chưa thanh toán'
    );
END;
GO
-- Hàm sắp xếp giá

CREATE PROCEDURE sp_tang_gia_theo_khoang
(
    @GiaMin DECIMAL(18,2),
    @GiaMax DECIMAL(18,2),
    @PhanTramTang INT
)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE cur CURSOR FOR
        SELECT MaSanPham, GiaBan
        FROM SanPham
        WHERE GiaBan BETWEEN @GiaMin AND @GiaMax;

        DECLARE @Ma NVARCHAR(20), @Gia DECIMAL(18,2);

        OPEN cur;
        FETCH NEXT FROM cur INTO @Ma, @Gia;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            UPDATE SanPham
            SET GiaBan = GiaBan + (GiaBan * @PhanTramTang / 100)
            WHERE MaSanPham = @Ma;

            FETCH NEXT FROM cur INTO @Ma, @Gia;
        END

        CLOSE cur;
        DEALLOCATE cur;

        COMMIT TRAN;
        SELECT N'Tăng giá thành công!' AS ThongBao;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        SELECT ERROR_MESSAGE() AS Loi;
    END CATCH
END;
GO
-- Procedure Cập nhật thanh toán
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatThanhToan
    @MaDon VARCHAR(30)
AS
BEGIN
    UPDATE dbo.DonHang
    SET TrangThai = N'Đã thanh toán'
    WHERE MaDon = @MaDon;
END;
GO

CREATE PROCEDURE sp_giam_gia_theo_khoang
(
    @GiaMin DECIMAL(18,2),
    @GiaMax DECIMAL(18,2),
    @PhanTramGiam INT
)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE cur CURSOR FOR
        SELECT MaSanPham, GiaBan
        FROM SanPham
        WHERE GiaBan BETWEEN @GiaMin AND @GiaMax;

        DECLARE @Ma NVARCHAR(20), @Gia DECIMAL(18,2), @GiaMoi DECIMAL(18,2);

        OPEN cur;
        FETCH NEXT FROM cur INTO @Ma, @Gia;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @GiaMoi = @Gia - (@Gia * @PhanTramGiam / 100);

            IF (@GiaMoi < 0)
                SET @GiaMoi = 0;

            UPDATE SanPham
            SET GiaBan = @GiaMoi
            WHERE MaSanPham = @Ma;

            FETCH NEXT FROM cur INTO @Ma, @Gia;
        END

        CLOSE cur;
        DEALLOCATE cur;

        COMMIT TRAN;
        SELECT N'Giảm giá thành công!' AS ThongBao;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN;
        SELECT ERROR_MESSAGE() AS Loi;
    END CATCH
END;
GO




-- Procedure demo: lấy 5 sản phẩm giá cao nhất
CREATE PROCEDURE dbo.sp_demo_select_sanpham
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (5) 
        MaSanPham, Ten, GiaBan, TrangThai
    FROM dbo.SanPham
    ORDER BY GiaBan DESC;
END;
GO
-- Procedure Giao dịch 
CREATE OR ALTER PROCEDURE dbo.sp_XacNhanThanhToan_Tran
    @MaDon VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.DonHang WHERE MaDon = @MaDon)
        BEGIN
            PRINT N'Lỗi: Không tìm thấy đơn hàng';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        UPDATE dbo.DonHang
        SET TrangThai = N'Đã thanh toán'
        WHERE MaDon = @MaDon;

        COMMIT TRANSACTION;
        PRINT N'Giao dịch thành công.';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT N'Lỗi hệ thống: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

-- Procedure dùng CURSOR + TRANSACTION để tăng giá sản phẩm dưới 50000
CREATE PROCEDURE dbo.sp_cursor_tang_gia_va_transaction
    @PhanTramTang DECIMAL(5,2) = 10
AS
BEGIN 
    SET NOCOUNT ON;

    IF @PhanTramTang IS NULL OR @PhanTramTang <= 0
    BEGIN
        RAISERROR(N'Phần trăm tăng giá phải là một giá trị dương.', 16, 1);
        RETURN;
    END;

    DECLARE @MaSP VARCHAR(30);
    DECLARE @GiaBanCu DECIMAL(12,2);
    DECLARE @GiaBanMoi DECIMAL(12,2);
    DECLARE @ErrorCount INT = 0;

    BEGIN TRANSACTION;

    DECLARE sp_cursor CURSOR LOCAL FOR
        SELECT MaSanPham, GiaBan
        FROM dbo.SanPham
        WHERE GiaBan < 50000
        ORDER BY MaSanPham;

    OPEN sp_cursor;
    FETCH NEXT FROM sp_cursor INTO @MaSP, @GiaBanCu;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @GiaBanMoi = @GiaBanCu * (1 + @PhanTramTang / 100.0);

        UPDATE dbo.SanPham
        SET GiaBan = @GiaBanMoi
        WHERE MaSanPham = @MaSP;

        IF @@ERROR <> 0
        BEGIN
            SET @ErrorCount = @ErrorCount + 1;
            BREAK;
        END;

        FETCH NEXT FROM sp_cursor INTO @MaSP, @GiaBanCu;
    END;

    CLOSE sp_cursor;
    DEALLOCATE sp_cursor;

    IF @ErrorCount > 0
    BEGIN
        ROLLBACK TRANSACTION;
        RAISERROR(N'Có lỗi xảy ra trong quá trình cập nhật giá. Đã ROLLBACK toàn bộ thay đổi.', 16, 1);
    END
    ELSE
    BEGIN
        COMMIT TRANSACTION;
        SELECT N'Đã tăng giá ' + CAST(@PhanTramTang AS VARCHAR(5)) 
               + N'% thành công cho các sản phẩm có giá < 50000 VND.' AS ThongBao;
    END
END;
GO
--Trigger Cộng điểm tích lũy khi đơn hàng chuyển sang 'Đã thanh toán'
CREATE OR ALTER TRIGGER dbo.trg_CongDiemThanhToan
ON dbo.DonHang
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Chỉ chạy khi cột TrangThai có sự thay đổi
    IF UPDATE(TrangThai)
    BEGIN
        UPDATE kh
        SET DiemTichLuy = kh.DiemTichLuy + CAST((i.TongTien / 100000) * 10 AS INT)
        FROM dbo.KhachHang kh
        JOIN inserted i ON kh.MaKhachHang = i.MaKhachHang
        JOIN deleted d ON i.MaDon = d.MaDon -- SỬA LỖI: Thêm dòng nối bảng deleted này vào
        WHERE i.TrangThai = N'Đã thanh toán' 
          AND d.TrangThai <> N'Đã thanh toán'; -- So sánh trạng thái mới (i) và cũ (d)
    END
END;
GO

-- Trigger kiểm tra trạng thái sản phẩm:
-- Không cho phép thêm/sửa chi tiết đơn hàng nếu sản phẩm không ở trạng thái 'Đang bán'
CREATE TRIGGER dbo.Trg_KiemTraTrangThaiSanPham
ON dbo.ChiTietDonHang
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.SanPham AS sp
            ON sp.MaSanPham = i.MaSanPham
        WHERE sp.TrangThai <> N'Đang bán'
    )
    BEGIN
        RAISERROR(N'Không thể bán sản phẩm đã ngừng kinh doanh!', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- Trigger kiểm tra giảm giá:
-- Không cho phép GiamGia lớn hơn SoLuong * DonGia
CREATE TRIGGER dbo.Trg_KiemTraGiamGiaHopLe
ON dbo.ChiTietDonHang
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted AS i
        WHERE i.GiamGia > (i.SoLuong * i.DonGia)
    )
    BEGIN
        RAISERROR(N'Số tiền giảm giá không được vượt quá tổng giá trị sản phẩm.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

-- Trigger kiểm tra ngày nhập phiếu:
-- Không cho phép nhập NgayNhap lớn hơn ngày hiện tại
CREATE TRIGGER dbo.trg_NhapNgayTrongTuongLai
ON dbo.PhieuNhap
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE NgayNhap > CAST(GETDATE() AS DATE)
    )
    BEGIN
        RAISERROR(N'NgayNhap khong duoc lon hon ngay hien tai.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

USE master;
GO

CREATE LOGIN [admin]    WITH PASSWORD = N'Admin@123',    CHECK_POLICY = ON;
CREATE LOGIN [quanly]   WITH PASSWORD = N'QuanLy@123',   CHECK_POLICY = ON;
CREATE LOGIN [nhanvien] WITH PASSWORD = N'NhanVien@123', CHECK_POLICY = ON;
CREATE LOGIN [khach]    WITH PASSWORD = N'Khach@123',    CHECK_POLICY = ON;
GO

USE BanhNgotDB;
GO


-- admin: có toàn quyền db_owner
CREATE USER [admin] FOR LOGIN [admin];
ALTER ROLE db_owner ADD MEMBER [admin];
GO

-- quanly: được CRUD tất cả bảng + EXECUTE
CREATE USER [quanly] FOR LOGIN [quanly];

GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO [quanly];
GRANT EXECUTE ON SCHEMA::dbo TO [quanly];
GO

-- nhanvien: đọc tất cả bảng, thêm/sửa đơn hàng, phiếu nhập, cập nhật khách
CREATE USER [nhanvien] FOR LOGIN [nhanvien];

GRANT SELECT ON SCHEMA::dbo TO [nhanvien];

GRANT INSERT, UPDATE ON dbo.DonHang        TO [nhanvien];
GRANT INSERT, UPDATE ON dbo.ChiTietDonHang TO [nhanvien];

GRANT INSERT, UPDATE ON dbo.PhieuNhap        TO [nhanvien];
GRANT INSERT, UPDATE ON dbo.ChiTietPhieuNhap TO [nhanvien];

GRANT INSERT ON dbo.KhachHang TO [nhanvien];
GRANT UPDATE ON dbo.KhachHang (DiemTichLuy) TO [nhanvien];

GRANT EXECUTE ON SCHEMA::dbo TO [nhanvien];
GO

-- khach: chỉ được xem danh mục và sản phẩm
CREATE USER [khach] FOR LOGIN [khach];

GRANT SELECT ON dbo.DanhMuc TO [khach];
GRANT SELECT ON dbo.SanPham TO [khach];
GO
ALTER TABLE SanPham
ADD RowVersion ROWVERSION