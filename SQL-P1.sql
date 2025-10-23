use sales_prj1;

-- Creating the table for the database
create table retail_sales(
transactions_id int primary key,
sale_date date,
sale_time time,	
customer_id int,
gender varchar(10),
age	int,
category varchar(15),
quantiy	int,
price_per_unit 	float,
cogs float,
total_sale float
)

-- Checking the first 10 records to identify if the correct data is imported or not
select * from retail_sales limit 10;

select count(*) from retail_sales;

truncate table retail_sales;


-- Checking all the columns if they have the null values
select * from retail_sales
where
transactions_id is null or sale_date is null or sale_time is null
or customer_id is null or gender is null or 
category is null or price_per_unit is null or cogs is null or total_sale is null;

-- Deleting those rows where we found out from thr above query
delete from retail_sales
where
transactions_id is null or sale_date is null or sale_time is null
or customer_id is null or gender is null or 
category is null or price_per_unit is null or cogs is null or total_sale is null;

-- DATA EXPLORATION

-- Checking how many customers we have
select count(distinct customer_id) as UNIQUE_CUSTOMERS from retail_sales;

-- //We have total 155 customer because one customer would have bought multiple items so these values are repeating

-- How many unique category we have in the table
select count(distinct category) as UNIQUE_CATEGORY from retail_sales;
-- // 3

-- DATA ANALYSIS and BUSINESS PROBLEMS

-- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05

select * from retail_sales 
where sale_date='2022-11-05';

-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold 
-- is more than 4 in the month of Nov-2022

select transactions_id,category, quantiy from retail_sales 
where category = 'Clothing' and DATE_FORMAT(sale_date, '%Y-%m') = '2022-11' and quantiy>=4;

-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
select category,count(*) as total_orders, sum(total_sale) as total_sales
from retail_sales
group by category;


-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
select avg(age) as AVG_AGE from retail_sales
where category="Beauty"
group by category;



-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
select transactions_id, total_sale from retail_sales
where total_sale >1000;


-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.

select category, gender, count(transactions_id) as no_of_transactions from retail_sales
group by category, gender
order by category;

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
select * from 
(SELECT 
    YEAR(sale_date) as year,
    MONTH(sale_date) as month,
    ROUND(AVG(total_sale), 2) AS AVG_SALE,
    rank() over(partition by year(sale_date) order by AVG(total_sale) desc) as rankk
FROM
    retail_sales
GROUP BY year, month) as t1 
where rankk=1;

-- // We cannot apply where condition on the table created by window function so we can use as the subquery
-- /// VERY VERY IMP QUESTION

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales

select customer_id, total_sale from retail_sales
order by total_sale desc
limit 5;
-- This is the individual Sale transactions

select customer_id, sum(total_sale) as total_sales from retail_sales
group by customer_id
order by total_sales desc
limit 5;



-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.

-- // Checking the unique customers in each category
select category, count(distinct customer_id) as unique_customers from retail_sales
group by category;

-- Let check how many customer purchases from all the categories
select customer_id , count(distinct category) from retail_sales
group by customer_id
having count(distinct category) = (select count(distinct category) from retail_sales);



-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17)

select shift, count(transactions_id) as no_of_orders from
(select *, 
	case 
		when hour(sale_time) <12 then 'Morning'
        when hour(sale_time) between 12 and 17 then 'Afternoon'
        when hour(sale_time) > 17 then 'Evening'
	end as shift
from retail_sales) as t
group by shift;

-- //// Another Approach to tackle this type of logic ////
-- Saving in the cte
with hourly_sales
as 
(select *, 
	case 
		when hour(sale_time) <12 then 'Morning'
        when hour(sale_time) between 12 and 17 then 'Afternoon'
        when hour(sale_time) > 17 then 'Evening'
	end as shift
from retail_sales)

select shift,count(*) as total_orders from hourly_sales
group by shift;
        


















