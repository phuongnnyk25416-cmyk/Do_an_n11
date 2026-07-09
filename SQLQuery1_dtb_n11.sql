-- 1. TẠO BẢNG
create table [USER] 
(
	[user_id] varchar(10) not null primary key,
	full_name nvarchar(100) not null,
	Email varchar(255) not null unique,
	[Password] varchar(255) not null,
	phone_number varchar(15),
	date_of_birth date not null,
	Gender nvarchar(10), 
	created_at datetime not null default getdate(),
	[Role] varchar(20) not null
)
create table CUSTOMER
(
	customerID varchar(10) not null primary key,
	[Membership-level] nvarchar(20) not null default N'Thường',
	reward_points int not null
)
create table ORGANIZER
(
	organizer_id varchar(10) not null primary key,
	organizer_name nvarchar(255) not null,
	organizer_email varchar(100) not null,
	organizer_phone varchar(15) not null,
	website_url varchar(255),
	[Description] nvarchar(max),
	Rating float,
	verified_at datetime
)
create table VENUE
(
	VenueID varchar(10) not null primary key,
	VenueName nvarchar(255) not null,
	[Address] nvarchar(255) not null unique,
	VenueType nvarchar(100),
	Capacity int not null,
	SeatMap nvarchar(max)
)
create table [EVENT]
(
	EventID varchar(10) not null primary key,
	EventName nvarchar(100) not null,
	EventTime datetime not null,
	EndTime datetime not null,
	Genre nvarchar(100),
	[Description] nvarchar(max),
	Poster varchar(500),
	[Status] nvarchar(20) not null,
	MaxTickets int not null,
	SoldCount int not null,
	organizer_id varchar(10) not null,
	VenueID varchar(10) not null
)
create table TICKET_TYPE
(
	TicketTypeID varchar(10) not null primary key,
	TicketTypeName nvarchar(100) not null,
	Price int not null,
	AvailableQuantity int not null,
	TotalQuantity int not null,
	Benefits nvarchar(max),
	ColorCode varchar(10),
	EventID varchar(10) not null
)
create table SEAT
(
	SeatCode varchar(10) not null,
	EventID varchar(10) not null,
	[Zone] nvarchar(100) not null,
	SeatStatus nvarchar(100) not null,
	LockExpiredAt datetime,
	TicketTypeID varchar(10) not null
)
create table TICKET
(
	TicketID varchar(10) not null primary key,
	TicketCode varchar(50) not null unique,
	QRCode varchar(255) not null unique,
	Price int not null,
	TicketStatus nvarchar(50) not null,
	IssuedAt datetime not null default getdate(),
	OrderID varchar(10) not null,
	TicketTypeID varchar(10) not null,
	SeatCode varchar(10) not null,
	EventID varchar(10) not null
)
create table [ORDER]
(
	OrderID varchar(10) not null primary key,
	OrderCode varchar(50) not null unique,
	OrderStatus nvarchar(50) not null,
	TotalAmount int not null,
	DiscountAmount int not null default 0,
	FinalAmount int not null,
	CreatedAt datetime not null default getdate(),
	PaidAt datetime,
	ExpiredAt datetime,
	CancelledAt datetime,
	UpdatedAt datetime,
	customerID varchar(10) not null,
	CouponID varchar(10)
)
create table PAYMENT
(
	PaymentID varchar(10) not null primary key,
	PaymentCode varchar(50) not null unique,
	PaymentMethod nvarchar(50) not null,
	TransactionCode varchar(100),
	Amount int not null,
	PaymentDate datetime not null default getdate(),
	PaymentStatus nvarchar(50) not null,
	GatewayResponse nvarchar(max),
	CreatedAt datetime not null default getdate(),
	UpdatedAt datetime,
	OrderID varchar(10) not null unique
)
create table COUPON
(
	CouponID varchar(10) not null primary key,
	CouponCode varchar(50) not null unique,
	DiscountType nvarchar(50) not null,
	DiscountValue int not null,
	MaxDiscountAmount int,
	MinOrderValue int not null default 0,
	UsageLimit int,
	UsedCount int not null default 0,
	StartDate datetime not null,
	EndDate datetime not null,
	IsActive bit not null default 1,
	EventID varchar(10)
)
-- 2. HIỆU CHỈNH - RÀNG BUỘC ĐIỀU KIỆN (CHECK)
alter table [USER] 
add constraint Chk_USER_Gender check (Gender in (N'Nam', N'Nữ', N'Khác')),
	constraint Chk_USER_Role check ([Role] in ('Customer', 'Organizer'))

alter table VENUE 
add constraint Chk_VENUE_Capacity check (Capacity > 0)

alter table [EVENT] 
add constraint Chk_EVENT_Time check (EndTime > EventTime),
	constraint Chk_EVENT_Status check ([Status] in (N'Đang chuẩn bị', N'Đang mở bán', N'Đã đóng'))

alter table TICKET_TYPE 
add constraint Chk_TICKETTYPE_Price check (Price >= 0),
	constraint Chk_TICKETTYPE_TotalQuantity check (TotalQuantity > 0),
	constraint Chk_TICKETTYPE_AvailableQuantity check (AvailableQuantity >= 0 and AvailableQuantity <= TotalQuantity)

alter table SEAT 
add constraint Chk_SEAT_SeatStatus check (SeatStatus in (N'Trống', N'Đang giữ chỗ', N'Đã đặt'))

alter table TICKET 
add constraint Chk_TICKET_TicketStatus check (TicketStatus in (N'Hợp lệ', N'Đã sử dụng', N'Đã hủy'))

alter table [ORDER] 
add constraint Chk_ORDER_OrderStatus check (OrderStatus in ('Pending', 'Paid', 'Cancelled', 'Expired'))

alter table PAYMENT 
add constraint Chk_PAYMENT_PaymentStatus check (PaymentStatus in ('Pending', 'Success', 'Failed', 'Refunded'))

alter table COUPON
add constraint Chk_COUPON_DiscountValue check (DiscountValue > 0),
	constraint Chk_COUPON_EndDate check (EndDate >= StartDate)

-- TẠO KHÓA CHÍNH BẢNG SEAT
alter table SEAT 
add constraint Pk_SEAT primary key (SeatCode, EventID)

-- 3. HIỆU CHỈNH - RÀNG BUỘC KHÓA NGOẠI (FOREIGN KEY)
alter table CUSTOMER 
add constraint Fk_CUSTOMER_USER foreign key (customerID) references [USER]([user_id])

alter table ORGANIZER 
add constraint Fk_ORGANIZER_USER foreign key (organizer_id) references [USER]([user_id])

alter table [EVENT] 
add constraint Fk_EVENT_ORG foreign key (organizer_id) references ORGANIZER(organizer_id),
	constraint Fk_EVENT_Venue foreign key (VenueID) references VENUE(VenueID)

alter table TICKET_TYPE 
add constraint Fk_TICKETTYPE_Event foreign key (EventID) references [EVENT](EventID)

alter table TICKET 
add constraint Fk_TICKET_Order foreign key (OrderID) references [ORDER](OrderID),
	constraint Fk_TICKET_TicketType foreign key (TicketTypeID) references TICKET_TYPE(TicketTypeID),
	constraint Fk_TICKET_Seat foreign key (SeatCode, EventID) references SEAT(SeatCode, EventID)

alter table [ORDER] 
add constraint Fk_ORDER_customer foreign key (customerID) references CUSTOMER(customerID),
	constraint Fk_ORDER_Coupon foreign key (CouponID) references COUPON(CouponID)

alter table PAYMENT 
add constraint Fk_PAYMENT_Order foreign key (OrderID) references [ORDER](OrderID)

alter table COUPON 
add constraint Fk_COUPON_Event foreign key (EventID) references [EVENT](EventID)

alter table SEAT 
add constraint Fk_SEAT_Event foreign key (EventID) references [EVENT](EventID),
	constraint Fk_SEAT_TicketType foreign key (TicketTypeID) references TICKET_TYPE(TicketTypeID)

-- 4. NHẬP DỮ LIỆU MẪU

-- 1. USER
insert [USER] values
('U001',N'Yến Phương','yenphuong@gmail.com','123456','0901111111','2002-01-01',N'Nữ',GETDATE(),'Customer'),
('U002',N'Như Quỳnh','quynh@gmail.com','123456','0902222222','2004-02-02',N'Nữ',GETDATE(),'Customer'),
('U003',N'Cao Thanh Như Quỳnh','caothanhquynh@gmail.com','123456','0903333333','2001-03-03',N'Nữ',GETDATE(),'Organizer'),
('U004',N'Khánh Quỳnh','khanhquynh@gmail.com','123456','0904444444','2003-04-04',N'Nữ',GETDATE(),'Customer'),
('U005',N'Gia Phước','giaphuoc@gmail.com','123456','0905555555','2002-05-05',N'Nam',GETDATE(),'Customer'),
('U006',N'Ticketbox Event','ticketbox@gmail.com','123456','0906666666','2000-06-06',N'Khác',GETDATE(),'Organizer'),
('U007',N'Minh Anh','minhanh@gmail.com','123456','0907777777','2003-07-07',N'Nữ',GETDATE(),'Customer'),
('U008',N'Sky Entertainment','sky@gmail.com','123456','0908888888','2000-08-08',N'Khác',GETDATE(),'Organizer'),
('U009',N'Galaxy Media','galaxy@gmail.com','123456','0909999999','2000-09-09',N'Khác',GETDATE(),'Organizer'),
('U010',N'Sun Event','sun@gmail.com','123456','0910101010','2000-10-10',N'Khác',GETDATE(),'Organizer'),
('U011',N'Ngọc Hân','ngochan@gmail.com','123456','0911111111','2004-11-11',N'Nữ',GETDATE(),'Customer'),
('U012',N'Thanh Tùng','thanhtung@gmail.com','123456','0912121212','2002-12-12',N'Nam',GETDATE(),'Customer'),
('U013',N'Org Chờ Duyệt','chuaduyet@gmail.com','123456','0999999999','2000-01-01',N'Nam',GETDATE(),'Organizer')
---Xem kết quả 
select * from [USER]

-- 2. VENUE
insert VENUE values
('V001',N'Nhà hát Hòa Bình',N'240 Đường 3/2 TP.HCM',N'Nhà hát',2000,N'Sơ đồ A'),
('V002',N'Sân vận động Thống Nhất',N'138 Đào Duy Từ TP.HCM',N'Sân vận động',5000,N'Sơ đồ B'),
('V003',N'Nhà thi đấu Phú Thọ',N'Lý Thường Kiệt TP.HCM',N'Nhà thi đấu',3000,N'Sơ đồ C'),
('V004',N'Gem Center',N'8 Nguyễn Bỉnh Khiêm TP.HCM',N'Trung tâm sự kiện',1500,N'Sơ đồ D'),
('V005',N'White Palace',N'194 Hoàng Văn Thụ TP.HCM',N'Hội nghị',2500,N'Sơ đồ E'),
('V006',N'Riverside Palace',N'360D Bến Vân Đồn TP.HCM',N'Trung tâm sự kiện',2000,N'Sơ đồ F')
---Xem kết quả 
select * from VENUE

-- 3. CUSTOMER
insert CUSTOMER values
('U001',N'Thường',100),
('U002',N'VIP',500),
('U003',N'Thường',0),
('U004',N'Thường',200),
('U005',N'Vàng',700),
('U007',N'VIP',450),
('U011',N'Thường',150),
('U012',N'Thường',300)
---Xem kết quả 
select * from CUSTOMER

-- 4. ORGANIZER 
insert ORGANIZER values
('U003', N'Cao Thanh Như Quỳnh Event', 'caothanhquynh@gmail.com', '0903333333', 'quynhevent.com', N'Tổ chức sự kiện âm nhạc', 4.5, GETDATE()),
('U006', N'Ticketbox Event', 'ticketbox@gmail.com', '0906666666', 'ticketbox.vn', N'Nền tảng bán vé sự kiện', 4.8, GETDATE()),
('U008', N'Sky Entertainment', 'sky@gmail.com', '0908888888', 'skyevent.vn', N'Đơn vị tổ chức concert', 4.7, GETDATE()),
('U009', N'Galaxy Media', 'galaxy@gmail.com', '0909999999', 'galaxymedia.vn', N'Tổ chức chương trình giải trí', 4.6, GETDATE()),
('U010', N'Sun Event', 'sun@gmail.com', '0910101010', 'sunevent.vn', N'Tổ chức lễ hội và sự kiện', 4.4, GETDATE()),
('U013', N'Org Chờ Duyệt', 'chuaduyet@gmail.com', '0999999999', 'none.com', N'Test', 0, NULL)
---Xem kết quả 
select * from ORGANIZER

-- 5. EVENT 
insert [EVENT] values
('E001', N'Concert 2026', '2026-07-10 19:00', '2026-07-10 22:00', N'Âm nhạc', N'Đêm nhạc lớn', NULL, N'Đang mở bán', 3000, 2, 'U003', 'V001'),
('E002', N'Workshop Công nghệ', '2026-08-15 08:00', '2026-08-15 17:00', N'Công nghệ', N'Sự kiện công nghệ dành cho sinh viên',NULL, N'Đang chuẩn bị', 1000,1, 'U006', 'V002'),
('E003', N'Anh Trai Say Hi 2026', '2026-09-20 19:00', '2026-09-20 23:00', N'Âm nhạc', N'Concert Anh Trai Say Hi', NULL, N'Đang mở bán', 5000, 1, 'U008', 'V003'),
('E004', N'Anh Trai Vượt Ngàn Chông Gai', '2026-10-05 19:00', '2026-10-05 23:00', N'Giải trí', N'Show âm nhạc', NULL, N'Đang chuẩn bị',4000,0,'U010','V004'),
('E005', N'Show Ánh Sáng', '2026-11-01 18:00', '2026-11-01 22:00', N'Âm nhạc', N'Liveshow cuối năm', NULL, N'Đang mở bán', 3500, 1, 'U003', 'V005'),
('E006', N'Festival Sinh Viên', '2026-12-01 08:00', '2026-12-01 18:00', N'Sự kiện',N'Ngày hội sinh viên',NULL,N'Đang chuẩn bị',2500,0,'U009','V006'),
('E007', N'Show Test 3', GETDATE()+10, GETDATE()+11, N'Nhạc', N'Test', NULL, N'Đang mở bán', 1000, 0, 'U003', 'V001'),
('E008', N'Show Test 4', GETDATE()+10, GETDATE()+11, N'Nhạc', N'Test', NULL, N'Đang mở bán', 1000, 0, 'U003', 'V001'),
('E009', N'Show Test 5', GETDATE()+10, GETDATE()+11, N'Nhạc', N'Test', NULL, N'Đang mở bán', 1000, 0, 'U003', 'V001'),
('E010', N'Show Test 6', GETDATE()+10, GETDATE()+11, N'Nhạc', N'Test', NULL, N'Đang mở bán', 1000, 0, 'U003', 'V001'),
('E011', N'Concert Bom Tấn', GETDATE()+5, GETDATE()+6, N'Nhạc', N'Bán cực nhanh', NULL, N'Đang mở bán', 10, 8, 'U008', 'V001')
---Xem kết quả 
select * from [EVENT]

-- 6. TICKET_TYPE
insert TICKET_TYPE values
('TT01',N'VIP',2000000,99,100,N'Gần sân khấu','Vàng','E001'),
('TT02',N'Thường',500000,499,500,N'Ghế thường','Xanh','E001'),
('TT03',N'VIP Premium',3000000,49,50,N'Quà tặng','Đỏ','E002'),
('TT04',N'Standard',700000,299,300,N'Ghế tiêu chuẩn','Xanh','E003'),
('TT05',N'VIP',2500000,100,100,N'Khu VIP','Vàng','E004'),
('TT06',N'Thường',600000,399,400,N'Ghế thường','Xanh','E005'),
('TT07',N'Standard',200000,500,500,N'Ghế Standard','Trắng','E006'),
('TT08',N'SoldOut VIP',1000000,0,100,N'Hết vé','Đen','E001')
---Xem kết quả 
select * from TICKET_TYPE

-- 7. SEAT 
insert SEAT values
('A01','E001',N'Khu A',N'Đã đặt',NULL,'TT01'),
('A02','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('B01','E002',N'Khu B',N'Đã đặt',NULL,'TT03'),
('B02','E003',N'Khu B',N'Đã đặt',NULL,'TT04'),
('C01','E004',N'Khu C',N'Trống',NULL,'TT05'),
('D01','E005',N'Khu D',N'Đã đặt',NULL,'TT06'),
('A03','E001',N'Khu A',N'Đang giữ chỗ',GETDATE()-1,'TT01'),
('A04','E001',N'Khu A',N'Trống',NULL,'TT01'),
('C02','E004',N'Khu C',N'Trống',NULL,'TT05'),
('C03','E004',N'Khu C',N'Đã đặt',NULL,'TT05'),
('A05','E001',N'Khu A',N'Trống',NULL,'TT02'),
('A06','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A07','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A08','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A09','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A10','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A11','E001',N'Khu A',N'Đã đặt',NULL,'TT02'),
('A12','E001',N'Khu A',N'Đã đặt',NULL,'TT01')
---Xem kết quả 
select * from SEAT

-- 8. COUPON 
insert COUPON values
('CP01','SALE10',N'Phần trăm',10,200000,500000,100,1,'2026-01-01','2026-12-31',1,'E001'),
('CP02','WELCOME',N'Giảm tiền',50000,50000,300000,200,1,'2026-01-01','2026-12-31',1,'E002'),
('CP03','SUMMER',N'Phần trăm',15,300000,500000,100,1,'2026-05-01','2026-09-30',1,'E003'),
('CP04','VIP20',N'Phần trăm',20,500000,1000000,50,0,'2026-06-01','2026-12-31',1,'E004'),
('CP05','EVENT50',N'Giảm tiền',50000,50000,500000,100,1,'2026-01-01','2026-12-31',1,'E005'),
('CP06','NEWYEAR',N'Phần trăm',10,200000,300000,100,0,'2026-11-01','2026-12-31',1,'E006'),
('CP07','TOANSAN',N'Phần trăm',10,0,500000,1000,0,'2026-01-01','2026-12-31',1,NULL),
('CP08','MAXOUT',N'Giảm tiền',50000,0,50000,50,50,'2026-01-01','2026-12-31',1,'E001')
---Xem kết quả 
select * from COUPON

-- 9. ORDER 
insert [ORDER] values
('O001','ORD001','Paid',2000000,200000,1800000, GETDATE(), GETDATE(), NULL, NULL, NULL, 'U001','CP01'),
('O002','ORD002','Paid',500000,50000,450000, GETDATE(), GETDATE(), NULL, NULL, NULL, 'U002','CP02'),
('O003','ORD003','Pending',3000000,500000,2500000, GETDATE(), NULL, NULL, NULL, NULL, 'U004','CP03'),
('O004','ORD004','Cancelled',2500000,0,2500000, GETDATE(), NULL, NULL, GETDATE(), NULL, 'U005','CP04'),
('O005','ORD005','Paid',600000,50000,550000, GETDATE(), GETDATE(), NULL, NULL, NULL, 'U007','CP05'),
('O006','ORD006','Pending',700000,0,700000, GETDATE(), NULL, NULL, NULL, NULL, 'U012','CP06'),
('O008','ORD008','Cancelled',500000,0,500000, GETDATE(), NULL, NULL, GETDATE(), NULL, 'U001', NULL),
('O009','ORD009','Paid',3000000,0,3000000, GETDATE(), GETDATE(), NULL, NULL, NULL, 'U002', NULL),
('O022','ORD022','Paid',2000000,0,2000000, GETDATE(), GETDATE(), NULL, NULL, NULL, 'U004', NULL)
---Xem kết quả 
select * from [ORDER]

-- 10. PAYMENT 
insert PAYMENT values
('P001', 'PAY001', N'Momo', 'TX001', 1800000, GETDATE(), 'Success', NULL, GETDATE(), NULL, 'O001'),
('P002', 'PAY002', N'ZaloPay', 'TX002', 450000, GETDATE(), 'Success', NULL, GETDATE(), NULL, 'O002'),
('P003', 'PAY003', N'Ngân hàng', 'TX003', 2500000, GETDATE(), 'Pending', NULL, GETDATE(), NULL, 'O003'),
('P004', 'PAY004', N'Momo', 'TX004', 2500000, GETDATE(), 'Failed', NULL, GETDATE(), NULL, 'O004'),
('P005', 'PAY005', N'ZaloPay', 'TX005', 550000, GETDATE(), 'Success', NULL, GETDATE(), NULL, 'O005'),
('P006', 'PAY006', N'Ngân hàng', 'TX006', 700000, GETDATE(), 'Pending', NULL, GETDATE(), NULL, 'O006'),
('P008', 'PAY008', N'Momo', 'TX008', 500000, GETDATE(), 'Refunded', NULL, GETDATE(), NULL, 'O008'),
('P009', 'PAY009', N'ZaloPay', 'TX009', 3000000, GETDATE(), 'Success', NULL, GETDATE(), NULL, 'O009')
---Xem kết quả 
select * from PAYMENT

-- 11. TICKET 
insert TICKET values
('TK001','T001','QR001',2000000,N'Hợp lệ', GETDATE(), 'O001','TT01','A01','E001'),
('TK002','T002','QR002',500000,N'Hợp lệ', GETDATE(), 'O002','TT02','A02','E001'),
('TK003','T003','QR003',3000000,N'Hợp lệ', GETDATE(), 'O003','TT03','B01','E002'),
('TK004','T004','QR004',2500000,N'Đã hủy', GETDATE(), 'O004','TT05','C01','E004'),
('TK005','T005','QR005',600000,N'Hợp lệ', GETDATE(), 'O005','TT06','D01','E005'),
('TK006','T006','QR006',700000,N'Hợp lệ', GETDATE(), 'O006','TT04','B02','E003'),
('TK007','T007','QR007',500000,N'Đã hủy', GETDATE(), 'O008','TT02','A05','E001'),
('TK008','T008','QR008',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A06','E001'),
('TK009','T009','QR009',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A07','E001'),
('TK010','T010','QR010',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A08','E001'),
('TK011','T011','QR011',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A09','E001'),
('TK012','T012','QR012',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A10','E001'),
('TK013','T013','QR013',500000,N'Hợp lệ', GETDATE(), 'O009','TT02','A11','E001'),
('TK014','T014','QR014',2000000,N'Hợp lệ', GETDATE(), 'O022','TT01','A12','E001')
---Xem kết quả 
select * from TICKET


--5. TRUY VẤN DỮ LIỆU:
-- Câu 1: Tìm kiếm danh sách các sự kiện đang ở trạng thái "Đang mở bán" 
select EventID, EventName, [Status], EventTime, VenueID 
from [EVENT]
where [Status] = N'Đang mở bán' 

-- Câu 2: Liệt kê chi tiết sơ đồ chỗ ngồi kèm theo tên hạng vé và giá vé tương ứng của sự kiện mã 'E001'
select s.SeatCode, s.[Zone], s.SeatStatus, t.TicketTypeName, t.Price
from SEAT s join TICKET_TYPE t on s.TicketTypeID = t.TicketTypeID
where s.EventID = 'E001'

-- Câu 3: Lấy các mã giảm giá có mức giảm >= 15% hoặc áp dụng cho toàn sàn (EventID is null)
select CouponCode, DiscountType, DiscountValue, StartDate, EndDate, EventID
from COUPON
where IsActive = 1 and (EventID is null or DiscountValue >= 15)

-- Câu 4: Thống kê hiệu suất bán vé của tất cả sự kiện bằng cách tính toán số lượng vé còn lại dựa trên tổng vé phát hành và số vé đã bán
select EventID, EventName, TotalIssued=MaxTickets, TotalSold=SoldCount, RemainingTickets=(MaxTickets - SoldCount)
from [EVENT]

-- Câu 5: Thống kê tổng doanh thu thực tế thu được từ các đơn hàng đã thanh toán thành công.
select customerID, TotalRevenue = sum(FinalAmount)
from [ORDER]
where OrderStatus = 'Paid'
group by customerID

-- Câu 6: Liệt kê danh sách khách hàng và đếm tổng số đơn hàng họ đã đặt thành công, sắp xếp theo thứ tự số lượng đơn giảm dần
select u.[user_id], FullName=u.full_name, TotalSuccessfulOrders=count(o.OrderID)
from [USER] u join [ORDER] o on u.[user_id] = o.customerID
where o.OrderStatus = 'Paid'
group by u.[user_id], u.full_name
order by count(o.OrderID) desc

-- Câu 7: Liệt kê các loại vé sắp hết hoặc đã hết (AvailableQuantity <= 100)
select t.TicketTypeID, t.TicketTypeName, e.EventName, t.TotalQuantity, t.AvailableQuantity
from TICKET_TYPE t join [EVENT] e on t.EventID = e.EventID
where t.AvailableQuantity <= 100

-- Câu 8: Tìm các nhà tổ chức có Rating >= 4.5 và có ít nhất 1 sự kiện
select o.organizer_id, o.organizer_name, o.Rating, TotalEvents = count(e.EventID)
from ORGANIZER o join [EVENT] e on o.organizer_id = e.organizer_id
where o.Rating >= 4.5
group by o.organizer_id, o.organizer_name, o.Rating
having count(e.EventID) >= 1

-- Câu 9: Lấy danh sách các sự kiện đã phát sinh doanh thu thực tế (FinalAmount > 0)
select e.EventID, e.EventName, EventRevenue = sum(o.FinalAmount)
from [EVENT] e join (select distinct t.EventID, ord.OrderID, ord.FinalAmount 
                     from TICKET t join [ORDER] ord on t.OrderID = ord.OrderID 
                     where ord.OrderStatus = 'Paid') o on e.EventID = o.EventID
group by e.EventID, e.EventName
having sum(o.FinalAmount) > 0

-- Câu 10: Liệt kê các ghế đang ở trạng thái 'Đang giữ chỗ' hoặc 'Trống'
select SeatCode, EventID, [Zone], SeatStatus, LockExpiredAt
from SEAT
where SeatStatus in (N'Đang giữ chỗ', N'Trống')

-- Câu 11: Tìm thông tin khách hàng đã mua từ 1 vé trở lên, sắp xếp giảm dần
select o.customerID, u.full_name, u.Email, TotalTicketsBought = count(t.TicketID)
from [ORDER] o join TICKET t on o.OrderID = t.OrderID
               join [USER] u on o.customerID = u.[user_id]
where o.OrderStatus = 'Paid'
group by o.customerID, u.full_name, u.Email
having count(t.TicketID) >= 1
order by TotalTicketsBought desc

-- Câu 12: Tìm các khách hàng có lịch sử đơn hàng bị Hủy hoặc Đang chờ (Pending/Cancelled)
select customerID, SuspiciousOrders = count(OrderID)
from [ORDER]
where OrderStatus in ('Cancelled', 'Pending')
group by customerID

-- Câu 13: Thống kê tổng số tiền đang được giữ tạm thời theo từng sự kiện sắp diễn ra
select e.EventID, e.EventName, TemporaryHeldAmount = sum(o.FinalAmount)
from [ORDER] o join TICKET t on o.OrderID = t.OrderID
               join [EVENT] e on t.EventID = e.EventID
where o.OrderStatus = 'Paid' and e.EventTime > getdate()
group by e.EventID, e.EventName

-- Câu 14: Thống kê số tiền bị kẹt/hoàn theo từng trạng thái Refunded, Failed, Pending của từng sự kiện
select e.EventID, e.EventName, p.PaymentStatus, TotalMoney = sum(p.Amount)
from [EVENT] e join TICKET t on e.EventID = t.EventID
               join [ORDER] o on t.OrderID = o.OrderID
               join PAYMENT p on o.OrderID = p.OrderID
where p.PaymentStatus in ('Refunded', 'Failed', 'Pending')
group by e.EventID, e.EventName, p.PaymentStatus

-- Câu 15: Thống kê lượng giao dịch và trạng thái theo từng khung giờ trong ngày
select HourOfDay = datepart(hour, CreatedAt), OrderStatus, TotalTransactions = count(OrderID)
from [ORDER]
group by datepart(hour, CreatedAt), OrderStatus
order by TotalTransactions desc

-- Câu 16: Tính giá trị đơn hàng trung bình (AOV) của từng Ban tổ chức
select org.organizer_id, org.organizer_name, AverageOrderValue = avg(o.FinalAmount)
from ORGANIZER org join [EVENT] e on org.organizer_id = e.organizer_id
                   join (select distinct t.EventID, ord.OrderID, ord.FinalAmount 
                         from TICKET t join [ORDER] ord on t.OrderID = ord.OrderID) o on e.EventID = o.EventID
group by org.organizer_id, org.organizer_name

-- Câu 17: Kiểm tra các mã giảm giá có giới hạn sử dụng <= 100
select CouponCode, UsageLimit, UsedCount, IsActive
from COUPON
where UsageLimit <= 100 or UsedCount >= UsageLimit

-- Câu 18: Lấy danh sách khách hàng có đơn hàng chưa hoàn tất giao dịch (Pending hoặc Cancelled)
select u.[user_id], u.full_name, u.Email, o.OrderStatus, o.CreatedAt
from [ORDER] o join [USER] u on o.customerID = u.[user_id]
where o.OrderStatus in ('Pending', 'Cancelled')

-- Câu 19: Thống kê số ghế đã lấp đầy và tổng số ghế theo từng khu vực của các sự kiện
select a.EventID, a.[Zone], b.OccupiedSeats, a.TotalSeats
from 
    -- tính tổng số ghế
    (select EventID, [Zone], TotalSeats = count(SeatCode)
     from SEAT
     group by EventID, [Zone]) a
join 
    -- tính số ghế đã lấp đầy
    (select EventID, [Zone], OccupiedSeats = count(SeatCode)
     from SEAT
     where SeatStatus in (N'Đã đặt', N'Đang giữ chỗ')
     group by EventID, [Zone]) b 
on a.EventID = b.EventID and a.[Zone] = b.[Zone]

-- Câu 20: Tìm kiếm các cặp ghế đôi (2 ghế sát nhau trên cùng một hàng) 
----đã được đặt thành công (trạng thái "Đã đặt") thuộc cùng một phân khu của một sự kiện
select Seat_A = s1.SeatCode, Seat_B = s2.SeatCode, s1.[Zone], s1.EventID
from SEAT s1 join SEAT s2 on s1.EventID = s2.EventID and s1.[Zone] = s2.[Zone]
where s1.SeatStatus = N'Đã đặt' and s2.SeatStatus = N'Đã đặt'
  -- đảm bảo cùng một hàng (cùng bắt đầu bằng chữ A/B)
  and left(s1.SeatCode, 1) = left(s2.SeatCode, 1) 
  -- xóa chữ cái đầu để lấy số ghế cộng trừ trực tiếp
  and replace(s2.SeatCode, left(s2.SeatCode, 1), '') = replace(s1.SeatCode, left(s1.SeatCode, 1), '') + 1

-- Câu 21: Kết xuất danh sách gộp các tài khoản cần Admin đặc biệt lưu ý, bao gồm các Ban tổ chức chưa được duyệt 
-----và các Khách hàng VIP có điểm thưởng >= 400.
select AccountID = organizer_id, AccountName = organizer_name, AccountType = N'Ban tổ chức chờ duyệt'
from ORGANIZER
union all
select AccountID = c.customerID, AccountName = u.full_name, AccountType = N'Khách hàng VIP'
from CUSTOMER c join [USER] u on c.customerID = u.[user_id]
where c.[Membership-level] = 'VIP' and c.reward_points >= 400

-- Câu 22: Thống kê tổng số tiền giao dịch trên hệ thống phân loại chi tiết theo từng phương thức thanh toán và trạng thái thanh toán
select PaymentMethod, PaymentStatus, TotalAmount = sum(Amount)
from PAYMENT
group by PaymentMethod, PaymentStatus

-- Câu 23: Xếp hạng và trích xuất danh sách Top 5 khách hàng thân thiết có điểm thưởng tích lũy cao nhất
select top 5 c.customerID, FullName = u.full_name, u.Email, c.reward_points
from CUSTOMER c join [USER] u on c.customerID = u.[user_id]
order by c.reward_points desc

-- Câu 24: Kiểm tra các đơn hàng chưa thanh toán hoặc bị hủy nhưng hệ thống vẫn xuất vé
select o.OrderID, o.OrderStatus, o.customerID, t.TicketCode, t.TicketStatus
from [ORDER] o join TICKET t on o.OrderID = t.OrderID
where o.OrderStatus in ('Cancelled', 'Pending')

-- Câu 25: Thống kê số lượng giao dịch của từng phương thức thanh toán theo từng trạng thái
select PaymentMethod, PaymentStatus, TotalTransactions = count(PaymentID)
from PAYMENT
group by PaymentMethod, PaymentStatus

-- Câu 26: Xem lịch sử trạng thái xử lý hóa đơn kèm theo kết quả phản hồi từ cổng thanh toán
select o.OrderID, o.OrderStatus, p.PaymentMethod, p.PaymentStatus, o.CreatedAt
from [ORDER] o left join PAYMENT p on o.OrderID = p.OrderID

-- Câu 27: Truy vết chi tiết thông tin Người mua và tên Ban tổ chức tương ứng của từng đơn hàng
select distinct o.OrderID, BuyerName = u_buyer.full_name, OrganizerName = org.organizer_name, e.EventName
from [ORDER] o join TICKET t on o.OrderID = t.OrderID
               join [EVENT] e on t.EventID = e.EventID
               join [USER] u_buyer on o.customerID = u_buyer.[user_id]
               join ORGANIZER org on e.organizer_id = org.organizer_id

-- Câu 28: Lập danh sách các sự kiện có tỷ lệ bán vé yếu (dưới 50%)
select EventID, EventName, SoldCount, MaxTickets, SalesPerformanceRate=(SoldCount * 100.0 / MaxTickets)
from [EVENT]
where MaxTickets > 0 and (SoldCount * 100.0 / MaxTickets) < 50

-- Câu 29: Thống kê chi tiết tổng số lượng ghế phân loại theo từng trạng thái của mỗi sự kiện
select EventID, SeatStatus, Quantity=count(SeatCode)
from SEAT
group by EventID, SeatStatus

-- Câu 30: Tra cứu mức giá vé cao nhất (MAX) và thấp nhất (MIN) của từng sự kiện "Đang chuẩn bị"
select e.EventID, e.EventName, LowestPrice=min(t.Price), HighestPrice=max(t.Price)
from [EVENT] e join TICKET_TYPE t on e.EventID = t.EventID
where e.[Status] = N'Đang chuẩn bị'
group by e.EventID, e.EventName