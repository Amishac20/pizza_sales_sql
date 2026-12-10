use practice;

#Retrieve the total number of orders placed.
SELECT COUNT(order_id) AS total_orders
FROM orders;

#Calculate the total revenue generated from pizza sales.
SELECT ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id;

#Identify the most common pizza size ordered.
SELECT p.size, SUM(od.quantity) AS total_ordered
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY p.size
ORDER BY total_ordered DESC
LIMIT 1;

#List the top 5 most ordered pizza types along with their quantities.
SELECT pt.name, SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY total_quantity DESC
LIMIT 5;

#Join the necessary tables to find the total quantity of each pizza category ordered
SELECT pt.category, SUM(od.quantity) AS total_quantity
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.category
ORDER BY total_quantity DESC;

#Determine the distribution of orders by hour of the day.
SELECT HOUR(order_time) AS order_hour, COUNT(order_id) AS order_count
FROM orders
GROUP BY HOUR(order_time)
ORDER BY order_hour;

#Join relevant tables to find the category-wise distribution of pizzas.
SELECT pt.category, COUNT(p.pizza_id) AS pizza_count
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
GROUP BY pt.category
ORDER BY pizza_count DESC;

#Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT ROUND(AVG(daily_pizzas), 0) AS avg_pizzas_per_day
FROM (
    SELECT o.order_date, SUM(od.quantity) AS daily_pizzas
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    GROUP BY o.order_date
) AS daily_orders;

#Determine the top 3 most ordered pizza types based on revenue.
SELECT pt.name, ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY total_revenue DESC
LIMIT 3;

#Calculate the percentage contribution of each pizza type to total revenue.
SELECT
    pt.name,
    ROUND(
        SUM(od.quantity * p.price) * 100.0 / SUM(SUM(od.quantity * p.price)) OVER (),
        2
    ) AS revenue_share_pct
FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
JOIN order_details od ON p.pizza_id = od.pizza_id
GROUP BY pt.name
ORDER BY revenue_share_pct DESC;

#Analyze the cumulative revenue generated over time.
WITH daily_revenue AS (
    SELECT
        o.order_date,
        ROUND(SUM(od.quantity * p.price), 2) AS revenue
    FROM orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY o.order_date
)
SELECT
    order_date,
    revenue AS daily_revenue,
    ROUND(SUM(revenue) OVER (ORDER BY order_date), 2) AS cumulative_revenue
FROM daily_revenue
ORDER BY order_date;


#Determine the top 3 most ordered pizza types based on revenue for each pizza category.
WITH category_pizza_revenue AS (
    SELECT
        pt.category,
        pt.name,
        ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
    FROM pizza_types pt
    JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id
    JOIN order_details od ON p.pizza_id = od.pizza_id
    GROUP BY pt.category, pt.name
),
ranked_pizzas AS (
    SELECT
        category,
        name,
        total_revenue,
        RANK() OVER (PARTITION BY category ORDER BY total_revenue DESC) AS revenue_rank
    FROM category_pizza_revenue
)
SELECT
    category,
    name,
    total_revenue,
    revenue_rank
FROM ranked_pizzas
WHERE revenue_rank <= 3
ORDER BY category, revenue_rank;



