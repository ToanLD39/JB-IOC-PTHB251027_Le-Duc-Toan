--Tạo bảng--
--1--
create table customer
(
    customer_id varchar(5) primary key not null,
    customer_full_name varchar(100) not null,
    customer_email varchar(100) not null unique,
    customer_phone varchar(15) not null,
    customer_address varchar(255) not null
);

create table room(
    room_id varchar(5) primary key not null,
    room_type varchar(50) not null,
    room_price decimal(10, 2) not null,
    room_status varchar(20) not null,
    room_area int not null
);

create table booking(
    booking_id serial primary key not null,
    customer_id varchar(5) not null references customer(customer_id),
    room_id varchar(5) not null references room(room_id),
    check_in_date date not null,
    check_out_date date not null,
    total_amount decimal(10,2)
);

create table payment(
    payment_id serial primary key not null,
    booking_id int not null references booking(booking_id),
    payment_method varchar(50) not null,
    payment_date date not null,
    payment_amount decimal(10, 2) not null
);

--Thêm data--
--2--
insert into customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
values ('C001', 'Nguyen Anh Tu', 'tu.nguyen@example.com', '0912345678', 'Hanoi, Vietnam'),
       ('C002', 'Tran Thi Mai', 'mai.tran@example.com', '0923456789', 'Ho Chi Minh, Vietnam'),
       ('C003', 'Le Minh Hoang', 'hoang.le@example.com', '0934567890', 'Danang, Vietnam'),
       ('C004', 'Pham Hoang Nam', 'nam.pham@example.com', '0945678901', 'Hue, Vietnam'),
       ('C005', 'Vu Minh Thu', 'thu.vu@example.com', '0956789012', 'Hai Phong, Vietnam');

insert into room(room_id, room_type, room_price, room_status, room_area)
values ('R001', 'Single', 100.0, 'Available', 25),
       ('R002', 'Double', 150.0, 'Booked', 40),
       ('R003', 'Suite', 250.0, 'Available', 60),
       ('R004', 'Single', 120.0, 'Booked', 30),
       ('R005', 'Double', 160.0, 'Available', 35);

insert into booking(customer_id, room_id, check_in_date, check_out_date, total_amount)
values ('C001', 'R001', '2025-03-01', '2025-03-05', 400.0),
       ('C002', 'R002', '2025-03-02', '2025-03-06', 600.0),
       ('C003', 'R003', '2025-03-03', '2025-03-07', 1000.0),
       ('C004', 'R004', '2025-03-04', '2025-03-08', 480.0),
       ('C005', 'R005', '2025-03-05', '2025-03-09', 800.0);

insert into payment(booking_id, payment_method, payment_date, payment_amount)
values (1, 'Cash', '2025-03-05', 400.0),
       (2, 'Credit Card', '2025-03-06', 600.0),
       (3, 'Bank Transfer', '2025-03-07', 1000.0),
       (4, 'Cash', '2025-03-08', 480.0),
       (5, 'Credit Card', '2025-03-09', 800.0);

--Cập nhật dữ liệu--
--3--
update booking
set total_amount = r.room_price * (check_out_date - check_in_date)
from room r where r.room_status = 'Booked' and check_in_date < CURRENT_DATE;

--Xóa dữ liệu--
--4--
delete from payment
where payment_method = 'Cash' and payment_amount < 500.0;

--Truy vấn--
--5--
select customer_id, customer_full_name, customer_email, customer_phone, customer_address
from customer
order by customer_full_name;

--6--
select room_id, room_type, room_price, room_area
from room
order by room_price desc;

--7--
select c.customer_id, c.customer_full_name, b.room_id, b.check_in_date, b.check_out_date
    from customer c
        join booking b on b.customer_id = c.customer_id;

--8--
select c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount
from customer c
    left join booking b on b.customer_id = c.customer_id
    join payment p on p.booking_id = b.booking_id
order by p.payment_amount desc;

--9--
select *  from customer order by customer_full_name limit 3 offset 1;

--10--
select c.customer_id, c.customer_full_name, count(booking_id)
from customer c
    join booking b on b.customer_id = c.customer_id
group by c.customer_id, c.customer_full_name
having count(booking_id) > 2 and sum(b.total_amount) > 1000.0;

--11--
select r.room_id, r.room_type, r.room_price, sum(p.payment_amount)
from room r
join booking b on b.room_id = r.room_id
join payment  p on p.booking_id = b.booking_id
group by r.room_id, r.room_type, r.room_price
having sum(p.payment_amount) < 1000.0 and count(distinct b.customer_id) >= 3;

--12--
select c.customer_id, c.customer_full_name, r.room_id, sum(p.payment_amount)
from customer c
join booking b on b.customer_id = c.customer_id
join room r on r.room_id = b.room_id
join payment p on p.booking_id = b.booking_id
group by c.customer_id, r.room_id, c.customer_full_name
having sum(p.payment_amount) > 1000.0;

--13--
select *
from customer
where customer_full_name like '%Minh%' or customer_address like '%Hanoi%'
order by  customer_full_name;

--14--
select room_id, room_type, room_price
from room
order by room_price desc
limit 5 offset 5;

--View--
--15--
create view vw_customer_room as
select r.room_id, r.room_type, c.customer_id, c.customer_full_name
from room r
join booking b on b.room_id = r.room_id
join customer c on b.customer_id = c.customer_id
where b.check_out_date < '2025-03-10';

--16--
create view vw_customer_booking_room as
select c.customer_id, c.customer_full_name, r.room_id, r.room_area
from customer c
    join booking b on b.customer_id = c.customer_id
    join room r on r.room_id = b.room_id
where r.room_area > 30.0;

--Trigger--

--17--
create or replace function fn_check_insert_booking()
returns trigger as
$$
    begin
        if NEW.check_in_date > NEW.check_out_date then
            raise notice 'Ngày đặt phòng không thể sau ngày trả phòng được !';
        end if;
        return new;
    end;
$$
language plpgsql;

create trigger check_insert_booking
    before insert on booking
    for each row
    execute function fn_check_insert_booking();

--18--
create or replace function fn_update_room_status_on_booking()
returns trigger as
$$
    begin
    update room
        set room_status = 'Booked'
        where room_id = NEW.room_id;

    return new;
    end;
$$
language plpgsql;

create trigger update_room_status_on_booking
    after insert on booking
    for each row
    execute function fn_update_room_status_on_booking();

--Procedure--
--19--
create or replace procedure add_customer (p_customer_id varchar(5),
                                          p_customer_full_name varchar(100),
                                          p_customer_email varchar(100),
                                          p_customer_phone varchar(15),
                                          p_customer_address varchar(255)
                                         )
language plpgsql
as $$
    begin
        insert into customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
        values (p_customer_id, p_customer_full_name, p_customer_email, p_customer_phone, p_customer_address);
    end;
$$;

--20--
create or replace procedure add_payment(p_booking_id int, p_payment_method varchar(50), p_payment_date date,p_payment_amount numeric)
language plpgsql
as
$$
    declare exists_booking int;
    begin
        select count(*) into exists_booking
            from booking
            where booking_id = p_booking_id;

        if exists_booking = 0 then
            raise notice 'Không tồn tại mã phòng %', p_booking_id;
            return;
        end if;

        insert into payment (booking_id, payment_method, payment_date, payment_amount)
        values (p_booking_id, p_payment_method, p_payment_date, p_payment_amount);
    end;
$$;












