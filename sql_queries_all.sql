create database pizzahut;
use pizzahut;

create table orders (
order_id int not null,
order_date date not null,
order_time time not null,
primary key (order_id)
);

drop table orders;

create table order_details (
order_details_id int not null,
order_id int not null,
pizza_id text not null,
quantity int not null,
primary key (order_details_id)
);


-- Basic questions:
-- Retrieve the total number of orders placed.
-- Calculate the total revenue generated from pizza sales.
-- Identify the highest-priced pizza.
-- Identify the most common pizza size ordered.
-- List the top 5 most ordered pizza types along with their quantities. 


-- Retrieve the total number of orders placed.
select count(orde_id) as total_order from orders;

-- Calculate the total revenue generated from pizza sales.

select sum(price*quantity) as total_revenue
from pizzas pz
join order_details od;

#two decimal tak round off
SELECT 
    ROUND(SUM(price * quantity), 2) AS total_revenue
FROM
    pizzas pz
        JOIN
    order_details od;
 
-- Identify the highest-priced pizza.

SELECT 
    pz.name AS pizza_name, p.price AS price
FROM
    pizza_types pz
        JOIN
    pizzas p ON pz.pizza_type_id = p.pizza_type_id
ORDER BY p.price DESC
LIMIT 1;


-- Identify the most common pizza size ordered.

SELECT 
    p.size, COUNT(od.order_details_id) AS most_common
FROM
    pizzas p
        JOIN
    order_details od ON p.pizza_id = od.pizza_id
GROUP BY p.size
ORDER BY most_common DESC
LIMIT 1;


-- List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pizza_types.name,
    SUM(order_details.quantity) AS total_quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY total_quantity DESC
LIMIT 5;


-- Intermediate:
-- Join the necessary tables to find the total quantity of each pizza category ordered.
-- Determine the distribution of orders by hour of the day.
-- Join relevant tables to find the category-wise distribution of pizzas.
-- Group the orders by date and calculate the average number of pizzas ordered per day.
-- Determine the top 3 most ordered pizza types based on revenue.



-- Join the necessary tables to find the total quantity of each pizza category ordered.

select pizza_types.category as category , sum(order_details.quantity) as quantity 
from pizza_types 
join pizzas on pizza_types.pizza_type_id =pizzas.pizza_type_id
join order_details on pizzas.pizza_id = order_details.pizza_id
group by category 
order by quantity desc;

-- Determine the distribution of orders by hour of the day.

select hour(order_time) as hour , count(order_id) as count
from orders
group by hour;


-- Join relevant tables to find the category-wise distribution of pizzas.

SELECT 
    pizza_types.category AS category,
    COUNT(pizza_types.name) AS count
FROM
    pizza_types
GROUP BY category;


-- q9-> Join relevant tables to find the category-wise distribution of pizzas.
select round(avg(sum_quantity),0) as avg_order_day from 
(select orders.order_date , sum(order_details.quantity) as sum_quantity
from orders
join order_details
on orders.order_id = order_details.order_id
group by orders.order_date) as order_qunatity ;


-- q10 --> Determine the top 3 most ordered pizza types based on revenue(name , price , quantity).

select pizza_types.name as name ,
       round(sum(pizzas.price * order_details.quantity),2) as revenue
from pizza_types
join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join order_details on order_details.pizza_id = pizzas.pizza_id
group by name
order by revenue desc
limit 3;



-- Advanced:
-- Calculate the percentage contribution of each pizza type to total revenue.
-- Analyze the cumulative revenue generated over time.
-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.


-- q10-> Calculate the percentage contribution of each pizza type to total revenue.

select pizza_types.category as category ,
     round(( sum(pizzas.price * order_details.quantity)/
       (select sum(pizzas.price * order_details.quantity) from pizzas join order_details on pizzas.pizza_id= order_details.pizza_id)) *100 , 2)
       as revenue
from pizza_types
join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join order_details on order_details.pizza_id = pizzas.pizza_id
group by category
order by revenue desc;


-- q12-> Analyze the cumulative revenue generated over time 
select order_date, 
      round(sum(revenue) over(order by order_date),2) as com_revenue
from
(select orders.order_date ,
       sum(pizzas.price * order_details.quantity) as revenue
from pizzas
join order_Details on pizzas.pizza_id = order_details.pizza_id
join orders 
on order_Details.order_id = orders.order_id
group by orders.order_date) as sales;


-- q13 -> Determine the top 3 most ordered pizza types based on revenue for each pizza category?(rank , cte - common table expression)
select category , name , round(revenue,2)
from 
(select category , name , revenue ,
       rank() over(partition by category order by revenue desc) as ranking
from
(select pizza_types.category ,
       pizza_types.name,
       sum(pizzas.price * order_details.quantity) as revenue
from pizza_types
join pizzas
on pizza_types.pizza_type_id= pizzas.pizza_type_id
join order_details 
on pizzas.pizza_id = order_details.pizza_id 
group by pizza_types.category,pizza_types.name) as a ) as b
where ranking <=3;




























































































































