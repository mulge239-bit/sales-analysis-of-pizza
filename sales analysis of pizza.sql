-- pizza sales analysis project in MY SQL --

create database pizzahut;

create table orders (
order_id int not null,
order_date date not null,
order_time time not null,
primary key(order_id) );


create table orders_details (
order_details_id int not null,
order_id int not null,
pizza_id text not null,
quantity int not null,
primary key(order_details_id) );

-- Retrieve the total number of orders placed.

select * from orders;
select count(order_id) as total_orders from orders;


-- calculate the total revenue generated from pizza sales.(joins).
SELECT 
    ROUND(SUM(orders_details.quantity * pizzas.price),
            2) AS total_sales
FROM
    orders_details
        JOIN
    pizzas ON pizzas.pizza_id = orders_details.pizza_id;
    
    
-- identify the highest-priced pizza.(limit 1 highest)

SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
ORDER BY pizzas.price DESC
LIMIT 1;


-- identify the most common pizza size odered.

SELECT 
    pizzas.size,
    COUNT(orders_details.order_details_id) AS order_count
FROM
    pizzas
        JOIN
    orders_details ON pizzas.pizza_id = orders_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count DESC;

SELECT 
    pizzas.size,
    COUNT(orders_details.order_details_id) AS order_count
FROM
    pizzas
        JOIN
    orders_details ON pizzas.pizza_id = orders_details.pizza_id
GROUP BY pizzas.size
ORDER BY order_count asc;

-- list the top 5 most ordered pizza types along with their quantities.

SELECT 
    pizza_types.name, SUM(orders_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
        JOIN
    orders_details ON orders_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY quantity DESC
LIMIT 5;

-- join the necessary tables to find the total quantity of each pizza category ordered.
select pizza_types.category,
sum(orders_details.quantity)as quantity
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join orders_details
on orders_details.pizza_id = pizzas.pizza_id
group by pizza_types.category order by quantity desc;

-- determine the distribution of orders by hour of the day.
SELECT 
    HOUR(order_time), COUNT(order_id)
FROM
    orders
GROUP BY HOUR(order_time);

-- join relevant tables to find the category-wise distribution of pizzas.
select category , count(name) from pizza_types
group by category;

-- group the orders by date and calculate the average number of pizzas orders per day

SELECT 
    ROUND(AVG(quantity), 0) as avg_pizza_ordered_per_day
FROM
    (SELECT 
        orders.order_date, SUM(orders_details.quantity) AS quantity
    FROM
        orders
    JOIN orders_details ON orders.order_id = orders_details.order_id
    GROUP BY orders.order_date) AS order_quantity;
    
    -- determine the toop 3 most ordered pizza types based on revenue
    
     select pizza_types.name,
    sum(orders_details.quantity * pizzas.price) as revenue
    from pizza_types join pizzas
    on pizzas.pizza_type_id = pizza_types.pizza_type_id
    join orders_details
    on orders_details.pizza_id = pizzas.pizza_id
    group by pizza_types.name order by revenue desc limit 5;   
    
    -- calculate the percentage contribution of each pizza type to tool revenue.
    SELECT pizza_types.category,
    ROUND(SUM(orders_details.quantity * pizzas.price) / (SELECT 
                    ROUND(SUM(orders_details.quantity * pizzas.price),
                                2) AS total_sales
FROM
	orders_details
	  JOIN
	pizzas ON pizzas.pizza_id = orders_details.pizza_id) * 100,2) AS revenue
FROM pizza_types JOIN pizzas 
ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN orders_details 
ON orders_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.category
ORDER BY revenue DESC;


-- analyze the cumulative revenue generated over time.(daily income)

select order_date,
sum(revenue) over(order by order_date)as cum_revenue
from
(select orders.order_date,
sum(orders_details.quantity * pizzas.price)as revenue
from orders_details join pizzas
on orders_details.pizza_id = pizzas.pizza_id
join orders
on orders.order_id = orders_details.order_id
group by orders.order_date) as sales;

-- determine the top 3 most ordered pizza types based on revenue for each pizza category.
select name ,revenue from
(select category,name,revenue,
rank() over(partition by category order by revenue desc)as rn
from
(select pizza_types.category,pizza_types.name,
sum((orders_details.quantity) * pizzas.price)as revenue
from pizza_types join pizzas
on pizza_types.pizza_type_id = pizzas.pizza_type_id
join orders_details
on orders_details.pizza_id = pizzas.pizza_id
group by pizza_types.category,pizza_types.name)as a)as b
where rn <=3;

  