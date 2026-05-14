create database Sell_insurance;
use Sell_insurance;

create table Customers (
	customer_id varchar(5) primary key,
    fullname varchar(50) not null,
    phone_number int not null unique,
    email varchar(50) not null unique,
    join_date date default (current_time)
);

create table Insurance_Packages (
	package_id varchar(5) primary key,
    package_name varchar(50) not null,
    max_limit decimal(18, 2) check (max_limit > 0),
    base_premium decimal(18, 2) not null
);

create table Policies (
	policy_id varchar(10) primary key,
    customer_id varchar(5) not null,
    package_id varchar(5) not null,
    start_date date not null,
    end_date date not null,
    status varchar(50) default 'Active' 'Exried' 'Cancelled',
    foreign key (customer_id) references Customers(customer_id),
    foreign key (package_id) references Insurance_Packages(package_id)
);

create table Claims (
	claim_id varchar(10) primary key,
    policy_id varchar(10) not null,
    claim_date date not null,
    claim_amount decimal(18, 2) check (claim_amount > 0),
    status varchar(50) default'Pending',
    foreign key (policy_id) references Policies(policy_id)
);

create table Claim_Processing_Log (
	log_id varchar(5) primary key,
    claim_id varchar(10) not null,
    action_detail varchar(100) not null,
    recorded_at datetime not null,
    processor varchar(50) not null,
    foreign key (claim_id) references Claims(claim_id)
);

insert into Customers(customer_id, fullname, phone_number, email, join_date)
values ('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-05-01');

insert into Insurance_Packages(package_id, package_name, max_limit, base_premium)
values ('PKG01', 'Bảo hiểm Sức khỏe Gold', '500000000', '5000000'),
('PKG02', 'Bảo hiểm Ô tô Liberty', '1000000000', '15000000'),
('PKG03', 'Bảo hiểm Nhân thọ An Bình', '2000000000', '25000000'),
('PKG04', 'Bảo hiểm Du lịch Quốc tế', '100000000', '1000000'),
('PKG05', 'Bảo hiểm Tai nạn 24/7', '200000000', '2500000');

insert into Policies(policy_id, customer_id, package_id, start_date, end_date, status)
values ('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

insert into Claims(claim_id, policy_id, claim_date, claim_amount, status)
values ('CLM901', 'POL102', '2024-06-15', '12000000', 'Approved'),
('CLM902', 'POL103', '2025-10-20', '50000000', 'Pending'),
('CLM903', 'POL101', '2024-11-05', '5500000', 'Approved'),
('CLM904', 'POL105', '2026-01-15', '2000000', 'Rejected'),
('CLM905', 'POL102', '2025-02-10', '120000000', 'Approved');

insert into Claim_Processing_Log(log_id, claim_id, action_detail, recorded_at, processor)
values ('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');

-- cau 1: 
update Insurance_Packages
set base_premium = base_premium * 1.15
where max_limit > 500000000;

-- cau 2: 
delete from Claim_Processing_Log
where recorded_at < '2025-06-17';

-- Phan 2: 
-- cau 1: 
select *
from Policies
where status = 'Active'
and year(end_date) = 2026;

-- cau 2: 
select fullname, email
from Customers
where fullname like '%Hoang%'
and year(join_date) >= 2025;

-- cau 3: 

-- top 3 yeu cau boi thuong cs so tien cao nhat
select *
from Claims
order by claim_amount desc
LIMIT 3;

-- bo qua yeu cau cao nhat
select *
from Claims
order by claim_amount desc
limit 18446744073709551615 offset 1;

-- lay du lieu tu vi tri thu2 den thu4
select *
from Claims
order by claim_amount desc
limit 3 offset 1;

-- Phan 3: 
-- cau 1: 
select c.fullname, ip.package_name, p.start_date, cl.claim_amount
from Customers c
join Policies p
    on c.customer_id = p.customer_id
join Insurance_Packages ip
    on p.package_id = ip.package_id
left join Claims cl
    on p.policy_id = cl.policy_id;

-- cau 2: 
select c.fullname, SUM(cl.claim_amount) as total_claim_amount
from Customers c
join Policies p
    on c.customer_id = p.customer_id
join Claims cl
    on p.policy_id = cl.policy_id
where cl.status = 'Approved'
group by c.customer_id, c.fullname
having SUM(cl.claim_amount) > 50000000;

-- cau 3:
select ip.package_name, COUNT(p.customer_id) as total_customers
from Insurance_Packages ip
join Policies p
    on ip.package_id = p.package_id
group by ip.package_id, ip.package_name
order by  total_customers desc
limit 1;

-- Phan 4:
-- cau 1:
create index idx_policy_status_date
on Policies(status, start_date);

-- cau 2:
create view vw_customer_summary as
select c.fullname, COUNT(p.policy_id) as total_policies, SUM(ip.base_premium) as total_base_premium
from Customers c
join Policies p
    on c.customer_id = p.customer_id
join Insurance_Packages ip
    on p.package_id = ip.package_id
group by c.customer_id, c.fullname;

-- Phan 5
-- cau 1:

-- cau 2:
delimiter //
create trigger trg_prevent_delete_active_policy
before delete on Policies
for each row
begin
    if old.status = 'Active' then
        signal sqlstate '45000'
        set message_text = 'Cannot delete';
    end if;
end //
delimiter ;

-- Phan 6:
-- cau 1:

-- cau 2:

