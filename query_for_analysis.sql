select * from customer 

-- revenue generarted by male vs female customers 
select gender , sum(purchase_amount) as revenue 
from customer 
group by gender ;

--which customer used discount but spent more than the average purchase amount 
select customer_id,purchase_amount 
from customer
where discount_applied = 'Yes' and purchase_amount >= (select avg(purchase_amount) from customer) ;

-- top 5 categories with the highest average review ratings 
select category , avg(review_rating) as ratings 
from customer 
group by category 
order by ratings desc 
limit 5 ;

-- top 5 products with the highest average review ratings 
select item_purchased , avg(review_rating) as ratings 
from customer 
group by item_purchased 
order by ratings desc 
limit 5 ;

--Compare average purchase amounts between standard and express shipping 
select shipping_type , avg(purchase_amount) as avg_purchase
from customer 
where shipping_type in ('Standard', 'Express')
group by shipping_type ;

--do subscribed customers spend more than average spend & compare avg spend &
-- total revenue between subscribers and non subs 
select subscription_status , count(customer_id) as total_customers ,
avg(purchase_amount) as avg_spend , 
sum(purchase_amount) as total_revenue 
from customer 
group by subscription_status 
order by total_revenue , avg_spend  desc ;

-- which 5 products have the highest percentage of purchases with discounts applied
select item_purchased ,
round(100*sum(case when discount_applied = 'Yes' then 1 else 0 end )/ count(*),2)
as discount_rate from customer 
group by item_purchased 
order by discount_rate desc
limit 5 ;

--segment customers in new , loyal ,returning based on their total no previous purchases 
-- and show count of each segment 
with customer_type as (
select customer_id , previous_purchases ,
case 
 when previous_purchases = 1 then 'New' 
 when previous_purchases between 2 and 10 then  'Returning'
 else  'Loyal' 
 end as customer_segment 
from customer
)
select customer_segment , count(*) as "Number of customers " 
from customer_type 
group by customer_segment ;

-- top 3 most purchased products within each category 
with item_count as (
select category , item_purchased , count(customer_id) as total_orders ,
row_number() over (partition by category order by count(customer_id) desc ) as item_rank
from customer 
group by category , item_purchased  
)

select category , item_rank , item_purchased , total_orders
from item_count
where item_rank <= 3 ;

-- are customers who are repeat buyers (more than 5 orders) also likely to subscribe 
select subscription_status , 
count(customer_id) as repeat_buyers 
from customer 
where previous_purchases > 5
group by subscription_status 	

-- revenue contibution of each age group 
select age_group , sum(purchase_amount) as Revenue
from customer 
group by age_group 
order by revenue desc