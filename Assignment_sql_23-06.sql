
use `classicmodels`;

-- Assignment 1a ------------------------------------------------------------------------------------------------------------
select employeenumber,firstname,lastname from employees where jobtitle = "Sales Rep" and reportsto = 1102;

-- Assignment 1b--------------------------------------------------------------------------------------------------------------
select distinct productline from products where productline like "%cars";


-- Assignment 2----------------------------------------------------------------------------------------------------------------
select customernumber, customername, case when country in ("USA" , "Canada") then "North America"
when country in ("UK" , "France" ,"Germany") then "Europe"
else "Other"
end as CustomerSegment from customers;


-- Assignment 3a------------------------------------------------------------------------------------------------------------------
select productcode, sum(quantityordered) as total_ordered from orderdetails group by productcode order by total_ordered desc limit 10;
-- Assignment 3b------------------------------------------------------------------------------------------------------------------
select monthname(paymentdate)as payment_month, count(*) as num_payments from payments group by payment_month having num_payments > 20 order by num_payments desc;

-- Assignment 4a --------------------------------------------------------------------------------------------------------------------------------------------------
create database customers_orders;

use `customers_orders`;
create table customers(
    customer_id int primary key auto_increment,
    first_name varchar(50) not null,
    last_name varchar(50) not null,
    email varchar(255) unique,
    phone_number varchar(20)
);
desc customers;

-- Assignment 4b ----------------------------------------------------------------------------------------------------------------------------------------------------------
create table orders(
    order_id int primary key auto_increment,
    customer_id int,
    order_date date not null,
    total_amount decimal(10,2) check(total_amount>0),
    constraint fk_customers
    foreign key(customer_id) references customers(customer_id)
    on delete cascade
    on update cascade
);
desc orders;

-- Assignment 5 -------------------------------------------------------------------------------------------------------------------
use `classicmodels`;
select country, count(ordernumber) as order_count from customers left join orders on customers.customernumber = orders.customernumber 
group by country order by order_count desc limit 5;

-- Assignment 6 -------------------------------------------------------------------------------------------------------------------
create table project(
EmployeeId integer primary key auto_increment,
FullName varchar(50) not null,
Gender enum("Male","Female"),
ManagerId integer
);

insert into project values
(1,"Pranaya","Male",3),
(2,"Priyanka","Female",1),
(3,"Preety","Female",null),
(4,"Anurag","Male",1),
(5,"Sambit","Male",1),
(6,"Rajesh","Male",3),
(7,"Hina","Female",3);

select * from project;

select pro2.FullName as ManagerName, pro1.FullName as EmployeeName
from project as pro1 inner join project as pro2 on pro1.EmployeeId = pro2.ManagerId;


-- Assignment 7 -------------------------------------------------------------------------------------------------------------
create table facility(
FacilityId integer,
Name varchar(100),
State varchar(100),
Country varchar(100)
);

alter table facility modify column FacilityId integer primary key auto_increment;

alter table facility add column city varchar(100) not null after Name;

desc facility;


-- Assignment 8 --------------------------------------------------------------------------------
create view product_category_sales as 
select productlines.productline, sum(orderdetails.quantityordered * orderdetails.priceeach) as total_sales , 
count(distinct orders.ordernumber) as number_of_orders
from products inner join productlines on products.productline = productlines.productline
inner join orderdetails on products.productcode = orderdetails.productcode
inner join orders on orderdetails.ordernumber = orders.ordernumber
group by productlines.productline;

select * from product_category_sales;



-- Assignment 9 -----------------------------------------------------------------------------------
USE classicmodels;

CALL Get_country_payments(2003, 'France');

-- Assignment 10a -----------------------------------------------------------------------------------

USE classicmodels;
SELECT
    c.customerNumber,
    c.customerName,
    COUNT(o.orderNumber) AS Order_Frequency,
    RANK() OVER (ORDER BY COUNT(o.orderNumber) DESC) AS Customer_Rank
FROM customers c
LEFT JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName;


SELECT
    c.customerNumber,
    c.customerName,
    COUNT(o.orderNumber) AS Order_Frequency,
    DENSE_RANK() OVER (ORDER BY COUNT(o.orderNumber) DESC) AS Customer_Rank
FROM customers c
LEFT JOIN orders o
ON c.customerNumber = o.customerNumber
GROUP BY c.customerNumber, c.customerName;



-- Assignment 10b -----------------------------------------------------------------------------------
WITH OrderSummary AS
(
    SELECT
        YEAR(orderDate) AS Order_Year,
        MONTH(orderDate) AS Month_No,
        MONTHNAME(orderDate) AS Month_Name,
        COUNT(*) AS Order_Count
    FROM orders
    GROUP BY YEAR(orderDate),
             MONTH(orderDate),
             MONTHNAME(orderDate)
)

SELECT
    Order_Year,
    Month_Name,
    Order_Count,

    CONCAT(
        ROUND(
            (
                (Order_Count -
                 LAG(Order_Count) OVER
                 (PARTITION BY Month_No ORDER BY Order_Year))
                /
                LAG(Order_Count) OVER
                 (PARTITION BY Month_No ORDER BY Order_Year)
            ) * 100
        ),
        '%'
    ) AS YoY_Percentage

FROM OrderSummary
ORDER BY Order_Year, Month_No;






-- Assignment 11 ------------------------------------------------------------------------------------------------
select productline, count(*) as Total from products where buyprice > ( select avg(buyprice) from products) group by productline order by total desc;

-- Assignment 12  ----------------------------------------------------------------------------------------------------
CREATE DATABASE EmployeeDB;

USE EmployeeDB;

CREATE TABLE Emp_EH (
    EmpID INT PRIMARY KEY,
    EmpName VARCHAR(100),
    EmailAddress VARCHAR(100)
);

SHOW TABLES;

DELIMITER $$

CREATE PROCEDURE Insert_Emp_EH(
    IN p_EmpID INT,
    IN p_EmpName VARCHAR(100),
    IN p_EmailAddress VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error occurred' AS Message;
    END;

    INSERT INTO Emp_EH(EmpID, EmpName, EmailAddress)
    VALUES(p_EmpID, p_EmpName, p_EmailAddress);

    SELECT 'Record inserted successfully' AS Message;
END $$

DELIMITER ;

CALL Insert_Emp_EH(101, 'Rahul', 'rahul@gmail.com');
SELECT * FROM Emp_EH;

CALL Insert_Emp_EH(101, 'Amit', 'amit@gmail.com');




-- Assignment 13  ----------------------------------------------------------------------------------------------------
show databases;

use	customers_orders;

CREATE TABLE Emp_BIT (
    Name VARCHAR(50),
    Occupation VARCHAR(50),
    Working_date DATE,
    Working_hours INT
);

INSERT INTO Emp_BIT VALUES
('Robin', 'Scientist', '2020-10-04', 12),
('Warner', 'Engineer', '2020-10-04', 10),
('Peter', 'Actor', '2020-10-04', 13),
('Marco', 'Doctor', '2020-10-04', 14),
('Brayden', 'Teacher', '2020-10-04', 12),
('Antonio', 'Business', '2020-10-04', 11);

DELIMITER $$

CREATE TRIGGER trg_emp_bit
BEFORE INSERT
ON Emp_BIT
FOR EACH ROW
BEGIN
    IF NEW.Working_hours < 0 THEN
        SET NEW.Working_hours = ABS(NEW.Working_hours);
    END IF;
END$$

DELIMITER ;

INSERT INTO Emp_BIT
VALUES ('John', 'Developer', '2020-10-05', -8);

SELECT * FROM Emp_BIT;





















