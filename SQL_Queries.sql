create database zepto_project;

use zepto_project;

# Data Exploration 
select * from zepto;

#count number of rows
select count(*) from zepto;

#sample data.
select * from zepto
limit 10;

#null values
select * from zepto
where name is null
or 
category is null
or
mrp is null
or 
discountPercent is null
or
discountedsellingprice is null
or 
weightingms is null
or
availableQuantity is null
or
outOfStock is null
or
quantity is null;


#difference product categories .
select distinct category
from zepto
order by category;


#products  in stock and out of stock.
select outofstock , count(sku_id)
from zepto
group by outofstock;


#product names present multiple times.
select name, count(sku_id) as "Number of SKUs"
from zepto
group by name
having count(sku_id) > 1
order by count(sku_id) desc;


#Data cleaning

#Product with price = 0

select * from zepto
where mrp = 0
or discountedsellingprice = 0;
 
delete from zepto
where mrp = 0;


#convert paise to rupee
update zepto
set mrp = mrp/100.0,
discountedsellingprice = discountedsellingprice/100.0;

select mrp, discountedsellingprice from zepto;

select * from zepto;
#Find the top 10 best value products based on discount percentage ?
select distinct name, mrp, discountpercent
from zepto
order by discountpercent desc
limit 10;

#What are the products with high mrp but out of stock.
select distinct name, mrp
from zepto
where outofstock = True and mrp > 300
order by mrp desc;


#Calculate estimated revenue for each category.
select category,
sum(discountedsellingprice * availableQuantity) as totalrevenue
from zepto
group by category
order by totalrevenue;

#Find all products where mrp is greater than 500 and discount is less than 10 percent
select distinct name , mrp, discountpercent
from zepto
where mrp > 500 and discountpercent < 10
order by mrp desc, discountpercent desc;


#Identify the top 5 categories offering the highest average discount.
 select category, 
 round(avg(discountpercent),2) as avg_discount
 from zepto
 group by category
 order by avg_discount desc
 limit 5;
 
 
 #Find the price per gram for products above 100g and sort by best values.
 select distinct name, weightingms, discountsellingprice,
 round(discountsellingprice/weightingms,2) as price_per_gram
 from zepto
 where weightingms >= 100
 order by price_per_gram;
 
 
 #Group the products into categories like low, medium, bulk.
 select distinct name, weightingms,
 case 
 when weightingms < 1000 then 'low'
 when weightingms < 5000 then 'Medium'
 else 'bulk'
 end as weight_category
 from zepto;
 
 
 #Which is the total inventory weight per category.
 select category,
 sum(weightingms * availableQuantity) as total_weight
 from zepto
 group by category
 order by total_weight;
 
 
#list all available products. (not out of stock).
select * 
from zepto
where outofstock = 'No';


#Find all products with discount greater than 20 %.
select * 
from zepto
where discountpercent > 20;


#Number of products per category.
select category, count(*) as total_products 
from zepto
group by category;


#Top 5 most expensive products based on MRP
select name, mrp
from zepto
order by mrp desc
limit 5;


#Average discount persent per category.
select category,
avg(discountpercent) as avg_discount
from zepto
group by category;


#Products that are low in stock (Availability quantity < 10).
select name, availablequantity
from zepto
where availablequantity < 10 ;


#Revenue generated per each product.
select name, 
sum(quantity * discountedsellingprice) as total_Revenue
from zepto
group by name ;



#Top 3 best selling products.
select name, 
sum(quantity) as total_sold
from zepto
group by name
order by total_sold desc
limit 3;


#Total revenue per category
select category,
sum(quantity * discountedsellingprice) as category_revenue
from zepto
group by category;


#Profit per product (MRP - Discounted price)
select name,
(mrp - discountedsellingprice) as profit_per_unit
from zepto;


#Which category gives the highest revenue ?
select category,
sum(quantity * discountedsellingprice) as revenue
from zepto
group by category
order by revenue desc
limit 1;


#Stock utilization percentage per product.alter
select name,
(quantity / (quantity + availablequantity)) * 100 stock_utilization_pct
from zepto;


#Out of stock products that had high sales earlier.
select name, quantity
from zepto
where outofstock = 'yes'
order by quantity desc;


#Which product need immediate restocking ?
select name, availablequantity
from zepto
where availablequantity < 10
and outofstock = 'No';


#Which products are least profitable ?
select name,
(discountedsellingprice - mrp) as profit_per_unit
from zepto
order by profit_per_unit asc;


#Category wise profit estimation.
select category,
sum((discountedsellingprice - mrp) * quantity) as total_profit
from zepto
group by category
order by total_profit desc;

#Stock utillization percentage ?

select name,
round((quantity * 100.0) / (quantity + availablequantity),2)
as stock_utilization_pct
from zepto;


#Category health status.
select category,
sum(quantity) as total_sales,
sum(availablequantity) as total_stock,
case
when sum(availablequantity) < 50 then 'Low stock'
when sum(quantity) < 20 then 'Low demand'
else 'Healthy'
end as category_status
from zepto
group by category;


#Case study : Revenue leakage due to heavy discounts.

#Which products are losing maximum revenue because of high discount ?

select name,
sum((mrp - discountedsellingprice) * quantity) as revenue_loss
from zepto
group by name
order by revenue_loss desc;


#Category level discount efficiency

#Is discount strategy generating volume ?

select category,
avg(discountpercent) as avg_discount,
sum(quantity) as total_units_sold
from zepto
group by category
order by avg_discount desc;


#CaseStudy - Inventory turnover & demand forcasting.alter
#which products are moving fast ?

select name,
 round(
 quantity / nullif(quantity + availablequantity, 0),2
 )
 as inventory_turnover_ratio
 from zepto
 order by inventory_turnover_ratio desc ;
 

#Dead stock Identification ?
select name, availablequantity
from zepto
where availablequantity > 100
and quantity = 0;


#Case study - Product segmentation (ABC Analysis)
#Classify products by revenue contribution.

with revenue_cte as (
select name ,
sum(quantity * discountedsellingprice) as revenue
from zepto
group by name
),
total_revenue as (
select sum(revenue) as total_rev from revenue_cte
)
select r.name,
r.revenue,
round((r.revenue/t.total_rev) *100, 2) as revenue_pct,
case
when (r.revenue / t.total_rev) >= 0.7 then 'A'
when (r.revenue / t.total_rev) >= 0.2 then 'B'
else 'C'
end as abc_category
from revenue_cte r
cross join total_revenue t
order by r.revenue desc;


#Case Study : sales vs discount sensitivity
#Rank products by discount effectiveness.

#Which produts actually respond to discounts ?
select name,
discountpercent,
quantity,
rank() over(
order by quantity desc
) as sales_rank
from zepto;


#Case Study : Out of stock revenue impact.
#Estimate lost revenue due to stockouts

#How much revenue are we losing due to out of stock products ?
select name,
quantity * discountedsellingprice as lost_revenue
from zepto
where outofstock = 'Yes';

#Opearational risk analysis.
#High demand but low inventory risk

select name, quantity, availablequantity
from zepto
where quantity > 50
and availablequantity < 10;

#Case study : Executive decision models
#Top products per category by revenue.
select * 
from (
select name, category,
sum(quantity * discountedsellingprice) as revenue,
rank() over(
partition by category
order by sum(quantity * discountedsellingprice) 
) as rnk
from zepto
group by category , name
) t
where rnk = 1;


#Case study: Category health Index.
#Category performance scoring.

select category,
sum(quantity) as total_sales,
sum(availablequantity) as stock,
round(avg(discountpercent),2) as avg_discount,
case
when sum(quantity) > 100 and sum(availablequantity) < 50 then 'High demand - low stock'
when sum(quantity) < 20 then 'low demand'
else 'stable'
end as category_health
from zepto
group by category;



