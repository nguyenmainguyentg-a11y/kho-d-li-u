-- Nếp Xanh | Nguyễn Mai Nguyên | 2311556455
-- Kết nối localhost bằng Windows Authentication. Chạy toàn bộ một lần.
USE [master];
GO
SET NOCOUNT ON;
IF DB_ID(N'2311556455') IS NOT NULL
    THROW 50001, N'Đã có database 2311556455. Dừng để bảo toàn dữ liệu.', 1;
EXEC(N'CREATE DATABASE [2311556455]');
EXEC [2311556455].sys.sp_executesql N'
SET XACT_ABORT ON;
BEGIN TRANSACTION;
CREATE TABLE dbo.Tastes(Id int PRIMARY KEY,Name nvarchar(40) NOT NULL UNIQUE);
CREATE TABLE dbo.CupSizes(Code nvarchar(1) PRIMARY KEY CHECK(Code IN (''M'',''L'')),Surcharge int NOT NULL CHECK(Surcharge>=0));
CREATE TABLE dbo.Drinks(
    Id int PRIMARY KEY, TasteId int NOT NULL REFERENCES dbo.Tastes(Id),
    Name nvarchar(100) NOT NULL UNIQUE, Description nvarchar(600) NOT NULL,
    Price int NOT NULL CHECK(Price>0),Photo varchar(80) NOT NULL UNIQUE,Active bit NOT NULL DEFAULT 1
);
CREATE TABLE dbo.Customers(
    Id int IDENTITY PRIMARY KEY, FullName nvarchar(80) NOT NULL,
    Email nvarchar(254) NOT NULL UNIQUE, PasswordHash varchar(200) NOT NULL
);
CREATE TABLE dbo.Orders(
    Id int IDENTITY PRIMARY KEY, CustomerId int NOT NULL REFERENCES dbo.Customers(Id),
    CreatedUtc datetime2 NOT NULL, RequestId uniqueidentifier NOT NULL,
    Total int NOT NULL CHECK(Total>0), UNIQUE(CustomerId, RequestId)
);
CREATE TABLE dbo.OrderLines(
    Id int IDENTITY PRIMARY KEY, OrderId int NOT NULL REFERENCES dbo.Orders(Id),
    DrinkId int NOT NULL REFERENCES dbo.Drinks(Id), DrinkName nvarchar(100) NOT NULL,
    SizeCode nvarchar(1) NOT NULL REFERENCES dbo.CupSizes(Code),
    Quantity int NOT NULL CHECK(Quantity BETWEEN 1 AND 99),
    UnitPrice int NOT NULL CHECK(UnitPrice>0), UNIQUE(OrderId, DrinkId, SizeCode)
);
INSERT dbo.CupSizes VALUES (''M'',0),(''L'',7000);
INSERT dbo.Tastes VALUES (1,N''Matcha''),(2,N''Trà rang''),(3,N''Gạo & sữa'');
INSERT dbo.Drinks(Id,TasteId,Name,Description,Price,Photo) VALUES
(1,1,N''Trà sữa matcha'',N''Matcha đánh cùng nước ấm rồi rót lên sữa lạnh. Ngụm đầu hơi chát, vị sữa dịu dần ở cuối ly.'',42000,''nep-1.jpg''),
(2,1,N''Trà sữa matcha dừa'',N''Vị béo của dừa ôm lấy lớp matcha đậm. Khuấy nhẹ trước khi uống để hai lớp quyện đều.'',45000,''nep-2.jpg''),
(3,1,N''Trà sữa matcha đậu đỏ'',N''Đậu đỏ nấu mềm đem lại vị ngọt bùi, cân bằng chút đắng của matcha. Dùng ống hút lớn để thưởng thức cả phần hạt.'',46000,''nep-3.jpg''),
(4,1,N''Trà sữa matcha nhài'',N''Nền trà nhài thoảng hương hoa, theo sau là vị xanh của matcha và lớp sữa mỏng.'',43000,''nep-4.jpg''),
(5,1,N''Trà sữa matcha yến mạch'',N''Sữa yến mạch làm dịu vị chát, để lại hương ngũ cốc nhẹ. Hợp với người thích vị trà tròn và mềm.'',47000,''nep-5.jpg''),
(6,1,N''Trà sữa matcha gạo'',N''Matcha pha với sữa gạo rang. Vị lá non đến trước, mùi gạo nướng còn lại sau mỗi ngụm.'',44000,''nep-6.jpg''),
(7,2,N''Trà sữa hojicha'',N''Lá trà rang cho nước màu hổ phách, hương gỗ ấm và vị bùi. Thêm sữa để vị rang trở nên êm hơn.'',40000,''nep-7.jpg''),
(8,2,N''Trà sữa ô long rang'',N''Ô long rang thơm như hạt dẻ, pha với vừa đủ sữa để giữ hậu vị trà thanh và dài.'',39000,''nep-8.jpg''),
(9,2,N''Trà sữa hồng trà rang'',N''Hồng trà đậm, hương rang rõ, sữa vừa phải. Một lựa chọn hợp với người thích vị trà nổi hơn vị ngọt.'',38000,''nep-9.jpg''),
(10,2,N''Trà sữa hojicha kem muối'',N''Lớp kem hơi mặn đi cùng trà rang và sữa lạnh. Thử nhấp qua lớp kem trước khi khuấy đều.'',44000,''nep-10.jpg''),
(11,2,N''Trà sữa lúa mạch'',N''Hương lúa mạch rang gợi mùi bánh nướng. Nền sữa êm, vị ngũ cốc dịu ở cuối ly.'',38000,''nep-11.jpg''),
(12,2,N''Trà sữa mè rang'',N''Mè rang xay mịn hòa vào trà sữa, tạo hương hạt đậm và vị béo kéo dài. Món có mè.'',41000,''nep-12.jpg''),
(13,3,N''Trà sữa gạo rang'',N''Trà ủ với gạo rang rồi thêm sữa. Mùi gạo thơm nhẹ như cơm cháy, vị sữa vừa phải.'',36000,''nep-13.jpg''),
(14,3,N''Trà sữa gạo lứt'',N''Gạo lứt rang tạo mùi hạt rõ hơn gạo trắng. Pha cùng trà và sữa cho hậu vị bùi, ít chát.'',39000,''nep-14.jpg''),
(15,3,N''Trà sữa gạo nếp'',N''Vị nếp thơm mềm trên nền trà sữa thanh. Chọn ly này nếu bạn thích hương gạo gần gũi.'',38000,''nep-15.jpg''),
(16,3,N''Sữa gạo rang'',N''Sữa gạo rang uống lạnh, thơm ngọt nhẹ từ hạt gạo. Không pha thêm trà.'',32000,''nep-16.jpg''),
(17,3,N''Matcha đá'',N''Matcha đánh tan với nước rồi làm lạnh bằng đá. Không thêm sữa để giữ trọn vị lá và chút chát đặc trưng.'',35000,''nep-17.jpg''),
(18,3,N''Trà gạo lứt'',N''Gạo lứt rang ủ lấy nước màu hổ phách. Vị nhẹ, thơm ấm và không thêm sữa.'',30000,''nep-18.jpg'');
COMMIT;
SELECT DB_NAME() AS DatabaseName, COUNT(*) AS Drinks, COUNT(DISTINCT TasteId) AS Tastes, (SELECT COUNT(*) FROM dbo.CupSizes) AS Sizes FROM dbo.Drinks;
';