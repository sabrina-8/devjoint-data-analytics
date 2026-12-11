
USE NorthWind;

-- DevJoint SQL - Tasks · Week 1

-- Task 1: The sales team wants a contact list for outreach: pull CompanyName, ContactName 
-- and ContactTitle from Customers, but only for contacts whose title contains the word "Owner" or "Manager". 
-- Sort it by country, then by company name within each country, and alias the columns to friendlier names for whoever reads the report.

select 
	company_name as `Company Name`,
    contact_name as `Contact Name`,
    contact_title as `Contact Title`
from customers
where contact_title like '%Owner%'
	or contact_title like '%Manager%'
order by country, company_name;


-- Task 2: Management wants to see "premium" inventory: products priced above $30 that still have more than 0 units in stock 
-- (so nothing that's technically premium but unsellable). Return product name, price and stock, sorted by price descending,
--  and separately report how many products qualify.

-- Task 2.1: the list 

select 
	product_name as `Product Name`,
    unit_price as `Unit price`,
    units_in_stock as `Units in stock`
from products
where unit_price>30 
	and units_in_stock>0
order by unit_price desc;

-- Task 2.2: how many products qualify

select
	count(*) as `Premium Products`
from products
where unit_price>30 
	and units_in_stock>0;


-- Task 3: Finance wants written confirmation that no product was ever entered into the system with a zero or negative price by mistake. Verify that for them.    

-- Task 3.1: products with a zero, negative or missing price

select 
	product_name as `Product Name`,
    unit_price as `Unit Price`
from products
where unit_price<=0 
	or unit_price is null;
    
-- Task 3.2: Summary.

select 
	count(distinct product_name) as `Total Products`,
    min(unit_price) as `Lowest Price`,
    sum(unit_price<=0) as `The number of zero or negative prices`,
    sum(unit_price is null) as `The number of Missing prices`
from products;
    
-- Conclusion: All 77 products were checked. None of them has a zero,
-- negative or missing (NULL) price. As an additional check, the lowest
-- price in the catalog is $2.50, which is above zero. Finance can be
-- confident that no product was entered with an invalid price.
    
    
-- Task 4: Find every order that was placed but has no ShippedDate yet, restricted to orders placed in 2013. 
-- Return the OrderID, CustomerID and OrderDate, and sort so the oldest unfulfilled orders show up first. 

-- Task 4a: unshipped orders placed in 2013, oldest first

select 	
	order_id as `Order ID`,
    customer_id as `Customer ID`,
    order_date as `Order Date`
from orders
where shipped_date is null
	and order_date>= '2013-01-01' 
    and order_date< '2014-01-01'
order by order_date;

-- Task 4b: orders and unshipped orders per year (explains the result of 4a)

select 
	year(order_date) as `Year`,
    count(*) as `Count of Orders`,
    sum(shipped_date is null) as `Count of Not shipped`
from orders
group by year(order_date)
order by year;

-- Conclusion: The query returns no rows because the database has no orders
-- from 2013: all 830 orders were placed between 1996 and 1998.


-- Task 5: A customer service rep wants to find all customers with incomplete address data — meaning either Region is missing or PostalCode is missing (or both).
--  Write a query for this situation, then write a second version that only catches customers missing both fields.

-- Task 5.1: either Region is missing or PostalCode is missing

select 
	customer_id as `Customer ID`,
    country as `Country`,
	company_name as `Company Name`,
    contact_name as `Contact Name`,
    region as `Region`,
    postal_code as `Postal Code`
from customers
where region is null
	or postal_code is null
    or region= ''
    or postal_code= '' ;

-- Task 5.2:  missing both fields.

select 
	customer_id as `Customer ID`,
    country as `Country`,
	company_name as `Company Name`,
    contact_name as `Contact Name`,
    region as `Region`,
    postal_code as `Postal Code`
from customers
where (region is null or region ='')
	and (postal_code is null or postal_code='');
    
    
-- Task 6: Marketing wants a contact list for a "decision-makers only" outreach campaign: pull the company name, contact name and title for every customer 
-- whose contact is senior enough to be an owner or a manager of any kind, sorted by country.

select 
	company_name as `Company Name`,
    contact_name as `Contact Name`,
    contact_title as `Contact Title`
from customers
where contact_title like '%Owner%'
	or contact_title like '%Manager%'
order by country;


-- Task 7: The warehouse wants a restock list: for every product whose stock has fallen below its reorder threshold, 
-- show the product name, current stock, and reorder level, with the most urgent shortages listed first.

select 
	product_name as `Product Name`,
    units_in_stock as `Current Stock`, 
    reorder_level as `Reorder Level`,
    reorder_level - units_in_stock as `Shortage`
from products
where units_in_stock < reorder_level
order by shortage desc;


-- Task 8: Look at how old each employee was when they were hired.
-- Is there anyone who joined the company unusually young or unusually late in life compared to the rest of the team?

select 
	employee_id as `Employee ID`,
	first_name as `First Name`,
    last_name as `Last Name`,
	timestampdiff(year, birth_date, hire_date) as `Y.O. when they were hired` ,
    avg(timestampdiff(year, birth_date, hire_date)) over () as `Avg Y.O.`
from employees
order by timestampdiff(year, birth_date, hire_date);


-- Task 9: Discontinuing a product should stop the company from reordering it, but might not immediately mean nothing is left on the shelf. 
-- Check whether that story actually holds here — are there discontinued products still sitting with stock on hand? 
-- What about units already on order from suppliers?

-- Task 9.1: Summary

select 
	count(*) as `Discontinued Products`,
    sum(units_in_stock > 0) as `Sum of units in stock`,
    sum(units_in_stock) as `Units in Stock (total)`,
    sum(units_on_order>0) as `Still on Order`,
    sum(units_on_order) as `Units on order (total)`
from products
where discontinued=1; 

-- Task 9.2: the products themselves.

select 
	product_name as `Product Name`,
    units_in_stock as `Units in Stock`,
    units_on_order as `Units on Order`
from products
where discontinued=1 
order by units_in_stock desc;


-- Task 10: Someone claims Chipotle-style psychological pricing (numbers just under a round figure, like $19.99) is common in this catalog.
-- Check whether that's actually true, or whether prices here tend to land on round dollar amounts instead.

-- Task 10.1: how many products fall into each price ending

select 
    case 
		when round(unit_price*100)%100=0 then 'Round (.00)'
		when round(unit_price*100)%100 in (95,99) then 'Psychological Pricing'
		else 'other'
	end as `Price Ending`,
count(*) as `Products`
from products
group by `Price Ending`;

-- Task 10.2: the products with psychological prices

select
	product_name as `Product Name`,
    unit_price as `Unit Price`
from products
where round(unit_price*100)%100 in (95,99);






