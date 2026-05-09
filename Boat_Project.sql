-- ============================================================
-- PROJECT  : Boat E-Commerce Sales Analysis
-- AUTHOR   : Natasha G
-- TOOL     : MySQL Workbench
-- DATASET  : 5 Tables — boat_customer, order_boat, order_detail, products, returns
-- ============================================================

-- ============================================================
-- STEP 1: DATABASE SETUP
-- ============================================================

create database boat;
use boat;

-- Preview all tables
select * from boat_customer;
select * from order_boat;
select * from order_detail;
select * from products;
select * from returns;


-- ============================================================
-- STEP 2: DATA CLEANING
-- ============================================================

-- ------------------------------------------------------------
-- Table 1: boat_customer
-- ------------------------------------------------------------

describe boat_customer;

-- Fixing column datatypes
alter table boat_customer
modify column name varchar(100);

alter table boat_customer
modify column last_name varchar(100);

alter table boat_customer 
modify column gender char(1);

alter table boat_customer 
modify column email varchar(100);

alter table boat_customer 
modify column phone varchar(20);

alter table boat_customer 
modify column city varchar(100),
modify column state varchar(100);

-- Standardizing mixed date formats (dd/mm/yyyy and dd-mm-yyyy) to DATE
set sql_safe_updates = 0;

update boat_customer 
set registration_date = 
case 
     when registration_date like '%/%'
          then str_to_date(registration_date, '%d/%m/%Y')
	 when registration_date like '%-%'
          then str_to_date(registration_date, '%d-%m-%Y')
end
where registration_date is not null;

-- Converting registration_date column datatype from text to date
alter table boat_customer
modify column registration_date date;


-- ------------------------------------------------------------
-- Table 2: order_boat
-- ------------------------------------------------------------

describe order_boat;

-- Standardizing order_date column to DATE
update order_boat
set order_date = 
case 
     when order_date like '%/%'
          then str_to_date(order_date, '%d/%m/%Y')
	 when order_date like '%-%'
          then str_to_date(order_date, '%d-%m-%Y')
end
where order_date is not null;

alter table order_boat 
modify column order_date date;

-- Standardizing shipped_date column to DATE
update order_boat
set shipped_date = 
case 
     when shipped_date like '%/%'
          then str_to_date(shipped_date, '%d/%m/%Y')
	 when shipped_date like '%-%'
          then str_to_date(shipped_date, '%d-%m-%Y')
end
where shipped_date is not null;

alter table order_boat 
modify column shipped_date date;

-- Standardizing delivery_date column to DATE
update order_boat
set delivery_date = 
case 
     when delivery_date like '%/%'
          then str_to_date(delivery_date, '%d/%m/%Y')
	 when delivery_date like '%-%'
          then str_to_date(delivery_date, '%d-%m-%Y')
end
where delivery_date is not null;

alter table order_boat 
modify column delivery_date date;

-- Fixing remaining column datatypes
alter table order_boat
modify column payment_method varchar(50),
modify column shipping_address varchar(100),
modify column order_status varchar(50),
modify column order_channel varchar(50);


-- ------------------------------------------------------------
-- Table 3: order_detail
-- ------------------------------------------------------------

describe order_detail;

-- Fixing discount_percent datatype from double to float
alter table order_detail
modify column discount_percent float;

-- Adding calculated amount column (quantity * unit_price after discount)
alter table order_detail
add column amount decimal(12,2);

set sql_safe_updates = 0;

update order_detail
set amount = (quantity * unit_price) - ((quantity * unit_price) * (discount_percent / 100)) 
where amount is null;


-- ------------------------------------------------------------
-- Table 4: products
-- ------------------------------------------------------------

describe products;

-- Fixing column datatypes
alter table products
modify column product_name varchar(250),
modify column category varchar(50),
modify column rating float,
modify column color varchar(50),
modify column model_number varchar(50),
modify column review varchar(50),
modify column review_tag varchar(50);


-- ------------------------------------------------------------
-- Table 5: returns
-- ------------------------------------------------------------

describe returns;

-- Standardizing return_date column to DATE
set sql_safe_updates = 0;

update returns 
set return_date = str_to_date(return_date, '%d-%m-%Y')
where return_date is not null;

alter table returns
modify column return_date date;

-- Fixing remaining column datatypes
alter table returns 
modify column reason varchar(250),
modify column refund_status varchar(500);


-- ============================================================
-- STEP 3: KEY PERFORMANCE INDICATORS (KPIs)
-- ============================================================

-- Total Customers
select count(customer_id) as total_customers 
from boat_customer;

-- Total Orders
select count(distinct order_id) as total_orders 
from order_boat;

-- Total Sales Revenue
select sum(amount) as total_revenue 
from order_detail;

-- Total Products
select count(product_id) as total_products 
from products;

-- Total Order Quantity
select sum(quantity) as total_order_quantity 
from order_detail;

-- Total Returns
select count(return_id) as total_returns 
from returns;


-- ============================================================
-- STEP 4: BUSINESS INSIGHTS & ANALYSIS
-- ============================================================

-- Q1: Total customers by state
select 
      state, 
      count(customer_id) as total_customers
from boat_customer
group by state 
order by total_customers desc;


-- Q2: Customer registrations by month
select 
      monthname(registration_date) as months,
      count(customer_id) as total_customers
from boat_customer
group by months
order by total_customers desc;


-- Q3: Number of orders by month
select 
      monthname(order_date) as months,
      count(order_id) as total_orders
from order_boat 
group by months
order by total_orders desc;


-- Q4: Number of orders by order channel
select 
      order_channel,
      count(distinct order_id) as total_orders
from order_boat
group by order_channel
order by total_orders desc;


-- Q5: Total sales amount by payment method
select 
      ob.payment_method,
      sum(od.amount) as total_amount
from order_boat ob
left join order_detail od on ob.order_id = od.order_id
group by payment_method
order by total_amount desc;


-- Q6: Total quantity sold by order channel
select
      ob.order_channel,
      sum(od.quantity) as total_quantity
from order_boat ob
left join order_detail od on ob.order_id = od.order_id
group by ob.order_channel
order by total_quantity desc;


-- Q7: Month with highest total sales
select 
       date_format(ob.order_date, '%Y-%m') as month,
       sum(od.amount) as total_amount
from order_boat ob
inner join order_detail od on ob.order_id = od.order_id
group by month
order by total_amount desc
limit 1;


-- Q8: Category with maximum number of products
select 
       category,
       count(product_id) as total_products
from products
group by category
order by total_products desc
limit 1;


-- Q9: Total products vs total returns by category
select 
      p.category,
      count(distinct od.product_id) as total_products,
      count(r.order_detail_id) as total_returns
from products p 
inner join order_detail od on p.product_id = od.product_id 
left join returns r on od.order_detail_id = r.order_detail_id
group by p.category;


-- Q10: Top 5 products by quantity sold in last 30 days
select 
     p.product_name,
     sum(od.quantity) as total_quantity,
     sum(od.amount) as total_sales
from products p
join order_detail od on p.product_id = od.product_id
join order_boat ob on od.order_id = ob.order_id
where ob.order_date >= date_sub((select max(order_date) from order_boat), interval 30 day)
group by p.product_name
order by total_quantity desc
limit 5;


-- Q11: Top 5 products by quantity sold in October
select 
    p.product_name,
    sum(od.quantity) as total_quantity
from order_detail od
inner join order_boat ob on od.order_id = ob.order_id
inner join products p on od.product_id = p.product_id
where month(ob.order_date) = 10
group by p.product_name
order by total_quantity desc
limit 5;


-- ============================================================
-- STEP 5: ADVANCED ANALYSIS USING SUBQUERIES
-- ============================================================

-- Q12: Cities with high customer count but low revenue contribution
select 
    bc.city,
    count(bc.customer_id) as total_customers,
    sum(od.amount) as total_revenue
from boat_customer bc
left join order_boat ob on bc.customer_id = ob.customer_id
join order_detail od on ob.order_id = od.order_id
group by bc.city
having 
    count(bc.customer_id) > (
        select avg(customer_count) 
        from (select count(customer_id) as customer_count 
              from boat_customer 
              group by city) as city_counts)
and
    sum(od.amount) < (
        select avg(city_revenue) 
        from (select sum(od2.amount) as city_revenue 
              from order_detail od2
              join order_boat ob2 on od2.order_id = ob2.order_id
              join boat_customer bc2 on ob2.customer_id = bc2.customer_id
              group by bc2.city) as city_revenues);


-- Q13: Percentage of customers who placed more than one order
create view percent_view as
select customer_id, count(order_id) as order_count
from order_boat 
group by customer_id 
having count(order_id) > 1;

select 
      round((count(distinct p.customer_id) / count(bc.customer_id)) * 100, 0) as repeat_customer_percent
from percent_view p
right join boat_customer bc on p.customer_id = bc.customer_id;


-- Q14: Products with high sales but low profit potential (high discount)
select 
    p.product_name,
    sum(od.quantity) as total_quantity,
    sum(od.amount) as total_sales,
    avg(od.discount_percent) as avg_discount
from products p
join order_detail od on p.product_id = od.product_id
group by p.product_name
having 
    sum(od.amount) > (
        select avg(total_sales) 
        from (select sum(amount) as total_sales 
              from order_detail 
              group by product_id) as sales_table)
and 
    avg(od.discount_percent) > (
        select avg(discount_percent) 
        from order_detail)
order by total_sales desc;


-- Q15: Products priced higher than average product price
select distinct 
      p.product_name,
      od.unit_price
from products p 
join order_detail od on p.product_id = od.product_id 
where od.unit_price > (
    select avg(unit_price) 
    from order_detail) 
order by od.unit_price desc;


-- Q16: Customers who have never returned any product
select distinct
      bc.customer_id,
      bc.name,
      bc.last_name
from boat_customer bc
left join order_boat ob on bc.customer_id = ob.customer_id 
left join order_detail od on ob.order_id = od.order_id 
left join returns r on od.order_detail_id = r.order_detail_id 
where r.order_detail_id is null;


-- Q17: Customers who placed orders but never made repeat purchases
select 
      ob.customer_id,
      bc.name,
      bc.last_name,
      count(ob.order_id) as total_orders
from order_boat ob
join boat_customer bc on ob.customer_id = bc.customer_id 
group by ob.customer_id, bc.name, bc.last_name 
having count(ob.order_id) = 1;


-- Q18: Products belonging to the highest revenue category
select distinct
      p.product_name,
      p.category
from products p 
where p.category = (
    select p2.category
    from products p2
    join order_detail od2 on p2.product_id = od2.product_id 
    group by p2.category 
    order by sum(od2.amount) desc
    limit 1)
order by p.product_name;


-- Q19: Products with return rate higher than overall return rate
select 
      p.product_name,
      round(count(r.return_id) / count(od.order_detail_id) * 100, 2) as return_rate_percent
from products p 
join order_detail od on p.product_id = od.product_id 
left join returns r on od.order_detail_id = r.order_detail_id 
group by p.product_name 
having return_rate_percent > (
    select round(count(r2.return_id) / count(distinct od2.order_detail_id) * 100, 2)
    from order_detail od2 
    left join returns r2 on od2.order_detail_id = r2.order_detail_id)
order by return_rate_percent desc;


-- Q20: Cities with lowest revenue but high return rate
select 
      bc.city,
      sum(od.amount) as total_revenue,
      round(count(r.return_id) / count(od.order_detail_id) * 100, 2) as return_rate_percent
from boat_customer bc
join order_boat ob on bc.customer_id = ob.customer_id
join order_detail od on ob.order_id = od.order_id
left join returns r on od.order_detail_id = r.order_detail_id
group by bc.city
having
     sum(od.amount) < (
         select avg(city_revenue) 
         from (select sum(od2.amount) as city_revenue
               from order_boat ob2
               join order_detail od2 on ob2.order_id = od2.order_id
               join boat_customer bc2 on ob2.customer_id = bc2.customer_id
               group by bc2.city) as rev_table)
and
    count(r.return_id) / count(od.order_detail_id) > (
        select count(r2.return_id) / count(od2.order_detail_id)
        from order_detail od2
        left join returns r2 on od2.order_detail_id = r2.order_detail_id)
order by total_revenue asc;


-- Q21: Cities with highest quality-related returns
select 
      bc.city,
      count(r.return_id) as quality_returns 
from boat_customer bc 
join order_boat ob on bc.customer_id = ob.customer_id 
join order_detail od on ob.order_id = od.order_id 
join returns r on od.order_detail_id = r.order_detail_id
where r.reason like '%quality%'
group by bc.city 
order by quality_returns desc;

-- ============================================================
-- END OF PROJECT
-- ============================================================
