-- Q1. Find the top 5 salespeople based on total revenue. 

with s as (
select sales_person , sum(amount) as total_sales , 
       dense_rank() over(order by sum(amount) desc ) as rn 
from sales_data 
group by sales_person
)
select sales_person from s 
where rn <= 5  

-- Q2. Find the bottom 5 salespeople based on total revenue. 

with s as (
select sales_person , sum(amount) as total_sales , 
       dense_rank() over(order by sum(amount) asc ) as rn 
from sales_data 
group by sales_person
)
select sales_person from s 
where rn <= 5  

--Q3. Find countries generating more than 100,000 in total sales. 

select country , sum(amount) as total_sale 
from sales_data 
group by country 
having sum(amount) > 100000 

--Q4. Find products with an average sales amount greater than 5,000.

select product , avg(amount) as avg_sales
from sales_data 
group by product 
having avg(amount) > 5000 

-- Q5. Find salespeople who have generated more than 50,000 in total revenue.

select sales_person , sum(amount) as total_revenue 
from sales_date 
group by sales_person 
having sum(amount) > 50000 

--Q6. Calculate total sales and total boxes shipped by country.

select country , sum(amount) as total_sales , sum(boxes_shipped) astota_bs

from sales_data 

group by country 

--Q7. Calculate average transaction value by salesperson.

select sales_person , avg(amount) as avg_sales 

from sales_data 

group by sales_person 

--Q8. Find the highest sales transaction for each country. 


select country , max(amount) as highest_sales 

from sales_data 

group by country 

--Q9. Find the lowest sales transaction for each product.

select country , min(amount) as lowest_sales

from sales_data 

group by country 

--10. Find the salesperson with the highest total revenue. 

with r as (

select sales_person , sum(amount) as total_revenue , dense_rank() over(order by sum(amount) desc) as rn 

from sales_data 

group by sales_person 
) 

select sales_person from r 
where rn = 1

--11. Find the second-highest revenue-generating salesperson.

with r as (

select sales_person , sum(amount) as total_revenue , 
                      dense_rank() over(order by sum(amount) desc ) as rn 
from sales_data 

group by sales_person 
)
select sales_person from r 

where rn = 1

--Q12. Find the third-highest revenue-generating salesperson. 


with r as (

select sales_person , sum(amount) as total_revenue , 
                      dense_rank() over(order by sum(amount) desc ) as rn 
from sales_data 

group by sales_person 
)
select sales_person from r 

where rn = 3

--Q13. Find salespeople whose total revenue is above the overall average salesperson revenue. 

with b as (select sales_person , 
      sum(amount) as total_sales , avg(sum(amount)) over() as avg_sales 
from sales_data 
group by sales_person ) 

select sales_person 
from b
where total_sales > avg_sales

--- Q14. Find products contributing more than 20% of total revenue.

with base as (

select product , sum(amount) as total_sales 

    from sales_data 

    group by product 
) , 

r as (

select product , total_sales , sum(total_sales) over() as overll_revenue

from base ) , 

f as (
select product ,total_sales ,overll_revenue, 
                       round(total_sales * 100.0 / overll_revenue , 2) as per_contribution
from r 

) 

select product  from f 
where per_contribution > 20 

-- Q15. Calculate each country's percentage contribution to total sales.

with base as (
select country , sum(amount) as total_sales , 
       sum(sum(amount)) over() as overall_sale 
       from sales_data 
       group by country )

select country ,
       round(total_sales * 100.0 / overall_sale , 2 ) as per_contribution 
from base 

--Q16. Categorize transactions into High, Medium and Low based on Amount. Use:
-- High: Amount above 10,000
-- Medium: Amount between 5,000 and 10,000
-- Low: Amount below 5,000.

select * , 
case when amount >= 10000 then 'High' 
when amount > 5000 and amount < 10000 then 'Medium'
when amount <= 5000 then 'Low' else 'others' end as 'transaction_category' 
from sales_data

--Q17. Count transactions in each sales category.

with b as 
(
select * , 
  case when amount > 10000 then 'High' 
     when amount between 5000 and 10000 then 'Medium'
     when amount < 5000 then 'Low' else 'others'
end as 'transaction_category' 
from sales_data
 )    

select transaction_category , 
       count(transaction_category)  as total_trasation
     from b  
     group by transaction_category

--Q18. Find salespeople who sold more than three different products. 

select sales_person , count(distinct product) as total_unique_sale 
from sales_data 
group by sales_person
having count(distinct product) > 3 

--Q19. Find countries where more than five salespeople made sales.

select country , count(distinct sales_person) as sales_people 
from sales_data
group by country 
having count(distinct sales_person) > 5 

--Q20. Find the number of transactions for each product and country combination.

select product , country , count(*) as total_transaction
from sales_data 
where amount is not null 
group by product , country 

--Q21. Find the highest-revenue product in each country.

with r as (

select product , country , sum(amount) as total_revenue , 
      DENSE_RANK() over(partition by country order by sum(amount) desc ) as rn 
      from sales_data 
      group by product , country 
      )

      select product , country , rn
      from r 
      where rn = 1

--Q22. Find salespeople whose total revenue is above their country's average salesperson revenue.

with b as (
select sales_person , country , sum(amount) as total_revenue ,
     avg(sum(amount)) over(partition by country) as country_avg 

    from sales_data 

group by sales_person , country 
)
select * from b 
where total_revenue > country_avg

--Q23. Find countries where average transaction value is above the overall average transaction value.

with b as 
(
select country , avg(amount) as avg_trac_value , AVG(avg(amount)) over()  as avg_overll_trac
from sales_data 
group by country )

select * from b 
where avg_trac_value > avg_overll_trac

--Q24. Find the product with the highest number of boxes shipped.

with base as (

select product  , sum(boxes_shipped) as total_box_shipped ,
       dense_rank() over(order by  sum(boxes_shipped)  desc) as rn 
from sales_data 
group by product 
)
select product from base 
where rn = 1

--Q25. Find salespeople who have sold every available product.

with b as (select sales_person , count(distinct product) as prd_count 
from sales_data 
group by sales_person ) 

select sales_person , prd_count 
from b 
where prd_count = (select count(distinct product) from sales_data)

--Q26. Calculate each salesperson's percentage contribution to total revenue.

with sales as 
(select sales_person , sum(amount) as total_sales ,
     sum(sum(amount)) over() as overll_revenue 
    from sales_data 
    group by sales_person
    )
select * , 
      round(total_sales * 100.0 / overll_revenue, 2 ) as contri_pct 
from sales 

--Q27. Find the top 10 sales transactions by amount, excluding the highest transaction.

with rn  as 
 (
 select *, dense_rank() over(order by amount desc) as r

from sales_data ) 

select * from rn 
where r > 1 and r <= 11

-- Q28. Identify duplicate transaction records based on all available columns.

select sales_person , country , product , date , amount , boxes_shipped , count(*)
from sales_data
group by sales_person , country , product , date , amount , boxes_shipped 
having count(*) > 1


--Q29. Find salespeople with equal total revenue.

with b as (
select sales_person , sum(amount) as total_revenue , 
     count(sum(amount) ) over(partition by sum(amount) ) as c
     from sales_data 
     group by sales_person 
)

select sales_person , total_revenue 
from b 
where c >= 2


--Q30. Find the top 10 salespeople using DENSE_RANK().

with s as (

select sales_person , 
      sum(amount) as total_sale , 
      dense_rank() over(order by sum(amount) desc) as rn  
from sales_data 
group by sales_person )

select * from s 
where rn <= 10 




