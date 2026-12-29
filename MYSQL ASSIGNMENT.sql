CREATE DATABASE  food_delivery_analytics;
USE  food_delivery_analytics;

CREATE TABLE customers(
customer_id INT PRIMARY KEY,
customer_name VARCHAR(30), 
email VARCHAR(40), 
phone VARCHAR(30), 
city VARCHAR(30),
signup_date DATE, 
customer_segment VARCHAR(40));

CREATE TABLE delivery_agents(
agent_id INT PRIMARY KEY, 
agent_name VARCHAR(30), 
city VARCHAR(40),
join_date DATE,
vehicle_type VARCHAR(30),
agent_rating DECIMAL (10,2));

CREATE TABLE restaurants (
restaurant_id INT PRIMARY KEY, 
restaurant_name VARCHAR(50), 
city VARCHAR(50), 
cuisine VARCHAR(100), 
rating DECIMAL(10,2), 
average_prep_time_mins INT, 
is_active VARCHAR(30));

CREATE TABLE orders(
order_id INT PRIMARY KEY,
customer_id INT, 
restaurant_id INT, 
agent_id INT, 
order_date DATE,
order_time TIME, 
order_status VARCHAR(30), 
item_count INT, 
subtotal DECIMAL(10,2), 
discount DECIMAL(10,2), 
delivery_fee DECIMAL(10,2), 
total_amount DECIMAL(10,2), 
payment_method VARCHAR(30), 
delivered_at DATETIME,
FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
FOREIGN KEY (restaurant_id) REFERENCES restaurants(restaurant_id),
FOREIGN KEY (agent_id) REFERENCES delivery_agents(agent_id)
);

-- PART A
SELECT * FROM customers;
SELECT * FROM delivery_agents;
SELECT * FROM orders;
SELECT * FROM restaurants;
-- 4. The relationship between four tables are 
-- Customer table shows the details about the cusutomer who have placed an order
-- Delivery_agents table shows the agents that have been assigned with the orders
-- Restaurants table shows which restaurants have received the orders
-- Order table shows the all overall data of the other tables, forming the parent table
SELECT * FROM customers LIMIT 10;
SELECT * FROM delivery_agents LIMIT 10;
SELECT * FROM restaurants LIMIT 10;
SELECT * FROM orders LIMIT 10;
SELECT 'customers' AS tables ,count(*) FROM customers
UNION ALL
SELECT 'delivery_agents', count(*) FROM delivery_agents 
UNION ALL
SELECT 'restaurants', count(*) FROM restaurants
UNION ALL
SELECT 'orders',count(*) FROM orders;
-- 8.  the columns in order table are                          
-- order_id : unique identifier for the order, primary key
-- customer_id : customer who placed the order, foreign key
-- restaurant_id : the restaurant from where the order was placed, foreign key
-- agent_id : the delivery agent that was assigned, foreign key
-- order_date : the date when the order was placed
-- order_time : time of order placed
-- order_status : current status to know whether - delivered,cancelled or pending
-- item_count : number of items ordered
-- subtotal :  amount of the item ordered
-- discount : discount applied for the order
-- delivery_fee : delivery charge
-- total_amount : the total amount along with discount and delivery fee
-- payment_method : the mode of payment for the order
-- delivered_at : date and time of delivery

-- PART B  
SELECT * FROM orders WHERE order_id IS NULL OR 
                           customer_id IS NULL OR 
                           restaurant_id IS NULL OR 
                           agent_id IS NULL OR 
                           order_date IS NULL OR 
                           total_amount IS NULL OR 
						    delivered_at IS NULL;
SELECT email, count(*) FROM customers WHERE email IS NULL GROUP BY email HAVING count(*)>1;
SELECT order_id, COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;
SELECT * FROM orders WHERE total_amount<=0;
SELECT * FROM orders WHERE discount>subtotal;
SELECT * FROM orders WHERE item_count IS NULL OR item_count<=0;
SELECT * FROM orders WHERE order_status='Delivered' AND delivered_at IS NULL; 
SELECT * FROM orders WHERE order_status='Cancelled' AND delivered_at IS NOT NULL;  
SELECT * FROM orders WHERE ABS(total_amount-(subtotal-discount+delivery_fee))> 0.01;
SELECT * FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id 
                        LEFT JOIN restaurants r ON r.restaurant_id = o.restaurant_id
                        LEFT JOIN delivery_agents d ON d.agent_id = o.agent_id 
                        WHERE c.customer_id IS NULL 
                        OR r.restaurant_id IS NULL
                        OR d.agent_id IS NULL;
                                                
-- PART C 
SELECT * FROM orders WHERE order_status='Delivered';
SELECT * FROM orders WHERE payment_method='UPI';
SELECT * FROM orders WHERE total_amount>1000;
SELECT * FROM customers WHERE city='Kochi';
SELECT * FROM restaurants WHERE rating >=4.5;
SELECT count(order_id) FROM orders;
SELECT sum(total_amount)AS revenue FROM orders WHERE order_status='Delivered';
SELECT avg(total_amount) AS avg_order_value FROM orders;
SELECT max(total_amount) AS highest_order,
       min(total_amount) AS lowest_order,
	   avg(total_amount) AS avg_order FROM orders;
SELECT sum(discount) AS total_discount FROM orders;

-- PART D 
SELECT customer_id,count(*) AS order_count FROM orders GROUP BY customer_id;
SELECT customer_id, sum(total_amount) AS delivered_spending FROM orders WHERE order_status='Delivered' GROUP BY customer_id;
SELECT c.customer_id,c.customer_name, sum(o.total_amount) AS spending_customers 
                    FROM customers c JOIN orders o ON c.customer_id = o.customer_id 
                    WHERE o.order_status = 'Delivered' 
                    GROUP BY c.customer_id, c.customer_name
                    ORDER BY spending_customers DESC LIMIT 10;
SELECT r.restaurant_id, r.restaurant_name, count(o.order_id), 
										   sum(CASE WHEN o.order_status='Delivered' THEN o.total_amount ELSE 0 END) AS revenue 
                                           FROM restaurants r LEFT JOIN orders o ON r.restaurant_id = o.restaurant_id
                                           GROUP BY restaurant_id,restaurant_name
                                           ORDER BY revenue DESC;   
SELECT r.restaurant_id, r.restaurant_name, sum(CASE WHEN o.order_status='Delivered' THEN o.total_amount ELSE 0 END) AS revenue
                                          FROM restaurants r JOIN orders o ON r.restaurant_id = o. restaurant_id
                                          GROUP BY restaurant_id, restaurant_name
                                          ORDER BY revenue DESC LIMIT 5;
SELECT r.restaurant_id, r.restaurant_name, avg(o.total_amount) AS avg_order_value FROM restaurants r 
										JOIN orders o ON r.restaurant_id = o.restaurant_id 
                                        GROUP BY restaurant_id, restaurant_name;
SELECT r.city, count(o.order_id) , sum(CASE WHEN o.order_status='Delivered' THEN o.total_amount ELSE 0 END) AS revenue 
                            FROM restaurants r JOIN orders o ON r.restaurant_id = o.restaurant_id  
                            GROUP BY city
                            ORDER BY revenue;
SELECT c.city, count(DISTINCT c.customer_id) AS customer_count, count(o.order_id) AS order_count
						    FROM customers c JOIN orders o ON c.customer_id = o.customer_id   
                            GROUP BY c.city;
SELECT d.agent_id,d.agent_name, count(o.order_id) AS compltd_delivery 
                            FROM delivery_agents d LEFT JOIN orders o ON o.agent_id = d.agent_id 
                            WHERE o.order_status='Delivered'
                            GROUP BY agent_id, agent_name;
SELECT d.city, avg(d.agent_rating) AS avg_rating FROM delivery_agents d GROUP BY city;  
SELECT r.cuisine, count(o.order_id) AS order_count 
                            FROM restaurants r LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
                            WHERE o.order_status ='Delivered'
                            GROUP BY cuisine ORDER BY order_count DESC;
SELECT payment_method, sum(CASE WHEN order_status='Delivered' THEN total_amount ELSE 0 END) AS revenue   
                           FROM orders GROUP BY payment_method; 
SELECT customer_id, count(*) AS customer_count FROM orders WHERE order_id >= 5 GROUP BY customer_id ;   
SELECT r.restaurant_id, r.restaurant_name FROM restaurants r JOIN orders o ON r.restaurant_id = o.restaurant_id WHERE order_id IS NULL;
SELECT d.agent_id, d.agent_name FROM delivery_agents d JOIN orders o ON d.agent_id = o.agent_id WHERE order_id IS NULL; 

-- PART E 
SELECT order_date, count(order_id) AS delivered_orders, sum(total_amount) AS revenue  
                              FROM orders WHERE order_status='Delivered' 
                              GROUP BY order_date ORDER BY order_date;
SELECT DATE_FORMAT(order_date,'%y-%m') AS month, sum(total_amount) AS revenue
                               FROM orders WHERE order_status='Delivered'
                               GROUP BY DATE_FORMAT(order_date,'%y-%m') ORDER BY month;
SELECT YEAR(order_date) AS year, sum(total_amount) AS revenue
				               FROM orders WHERE order_status ='Delivered'
                               GROUP BY YEAR(order_date) ORDER BY YEAR;
SELECT CASE WHEN weekday(order_date) THEN 'weekend' ELSE 'weekday' END AS  period,
                               count(*) AS delivered_orders,
						        sum(total_amount) AS revenue
                               FROM orders WHERE order_status='Delivered'
                               GROUP BY period;
SELECT DAYOFWEEK(order_date) AS busy_week, DAYNAME(order_date) AS day_name, count(order_id) AS order_count 
                               FROM orders GROUP BY DAYOFWEEK(order_date), DAYNAME(order_date) 
										    ORDER BY order_count DESC LIMIT 1;                              
SELECT DATE_FORMAT(order_date,'%y-%m') AS month , sum(total_amount) AS revenue 
                                FROM orders WHERE order_status='Delivered' 
                                GROUP BY DATE_FORMAT(order_date,'%y-%m') 
                                ORDER BY revenue DESC LIMIT 1;
SELECT MONTH(order_date) AS month, AVG(total_amount) AS avg_order_value 
                                 FROM orders WHERE order_status='Delivered' 
                                 GROUP BY month ORDER BY month DESC;
SELECT YEAR(order_date) AS year, sum(total_amount) AS revenue
				               FROM orders WHERE order_status ='Delivered'
                               GROUP BY YEAR(order_date) ORDER BY YEAR;
SELECT CASE WHEN order_time >='12:00:00' AND order_time <'15:00:00' THEN 'lunch' 
            WHEN order_time >='19:00:00' AND order_time<'22:00:00' THEN 'dinner' 
            END AS meal_time,
            count(*) AS order_count,
            sum(total_amount) AS revenue
            FROM orders WHERE order_status='Delivered'
            AND ((order_time >='12:00:00' AND order_time <'15:00:00' )
            OR (order_time >='19:00:00' AND order_time<'22:00:00'))
            GROUP BY meal_time;
WITH monthly AS (SELECT
                 DATE_FORMAT(order_date,'%y - %m - 01') AS month,
                 sum(total_amount) AS revenue FROM orders WHERE order_status='Delivered'
                 GROUP BY DATE_FORMAT(order_date,'%y - %m - 01'))
                 SELECT month, revenue, 
                 ROUND(100*(revenue - LAG(revenue) OVER (ORDER BY month))/ NULLIF(LAG(revenue) OVER (ORDER BY month),0),2) AS mom_grwth_pcrnt
                 FROM monthly ORDER BY month;

-- PART F 
SELECT o.order_id, c.customer_name, r.restaurant_name, o.total_amount FROM orders o JOIN customers c ON  c.customer_id = o.customer_id 
                                                                      JOIN restaurants r ON r.restaurant_id = o.restaurant_id;
SELECT order_id, c.city, r.city, d.agent_name FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id 
                                                            LEFT JOIN restaurants r ON r.restaurant_id = o.restaurant_id 
															LEFT JOIN delivery_agents d ON d.agent_id = o.agent_id;
SELECT c.customer_id, c.customer_name, coalesce(sum(o.total_amount),0) AS revenue FROM customers c 
                                                     LEFT JOIN orders o ON o.customer_id = c.customer_id 
                                                     AND order_status ='Delivered'
                                                     GROUP BY c.customer_id, c.customer_name;
SELECT c.*, o.order_id, o.order_status FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id;                                                     
SELECT r.*, o.order_id, o.order_status FROM restaurants r LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id;
SELECT d.agent_id, d.agent_name, COUNT(o.order_id) AS compltd_orders,
							    AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS delivery_duration
								FROM delivery_agents d LEFT JOIN orders o ON o.agent_id = d.agent_id
								AND o.order_status = 'Delivered'
                                AND o.delivered_at IS NOT NULL
                                GROUP BY d.agent_id, d.agent_name;                                                    
SELECT c.*, r.*, d.*, o.* FROM orders o LEFT JOIN delivery_agents d ON d.agent_id = o.agent_id 
                                LEFT JOIN restaurants r ON r.restaurant_id = o.restaurant_id 
                                LEFT JOIN customers c ON c.customer_id = o.customer_id;
SELECT r.restaurant_id, r.restaurant_name, d.agent_id, d.agent_name FROM restaurants r LEFT JOIN  delivery_agents d ON r.city = d.city;                               
                                                         
-- PART G 
WITH spending AS(
     SELECT c.customer_id, c.customer_name, COALESCE(sum(o.total_amount),0) AS amount
     FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
     WHERE order_status = 'Delivered'
     GROUP BY c.customer_id, c.customer_name)
     SELECT * FROM spending WHERE amount> (SELECT avg(amount) AS avg_amount FROM spending);
WITH rev AS (
     SELECT r.restaurant_id, r.restaurant_name, COALESCE(sum(o.total_amount),0) AS revenue
     FROM restaurants r LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
     WHERE order_status = 'Delivered'
     GROUP BY r.restaurant_id, r.restaurant_name)
     SELECT * FROM rev WHERE revenue> (SELECT avg(revenue) AS avg_revenue FROM rev);
SELECT * FROM orders WHERE total_amount>( SELECT avg(total_amount) FROM orders); 
WITH rev AS (
     SELECT r.restaurant_id, r.restaurant_name, sum(o.total_amount) AS revenue
     FROM restaurants r LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
     WHERE o.order_status = 'Delivered'
     GROUP BY r.restaurant_id, r.restaurant_name),
ranked AS(SELECT *, DENSE_RANK() OVER (ORDER BY revenue DESC) AS ranks FROM rev)
     SELECT restaurant_id, restaurant_name FROM ranked WHERE ranks= 2;
WITH monthly_revenue AS (
         SELECT month(order_date)AS month, sum(total_amount) AS revenue 
         FROM orders WHERE order_status = 'Delivered'
         GROUP BY month)
 SELECT * FROM monthly_revenue ORDER BY month;
WITH money AS (
         SELECT c.customer_id, c.customer_name ,sum(total_amount) AS money_spend
         FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
         WHERE order_status='Delivered'
         GROUP BY c.customer_id, c.customer_name)
SELECT * FROM money WHERE money_spend>10000; 
WITH rev AS (
   SELECT restaurant_id, sum(total_amount) AS money_spend 
   FROM orders WHERE order_status='delivered' 
   GROUP BY restaurant_id),
vol AS (
   SELECT restaurant_id, count(*) AS order_count
   FROM orders WHERE order_status= 'Delivered'
   GROUP BY restaurant_id)
SELECT r.restaurant_id, r.restaurant_name,
	   COALESCE(re.money_spend, 0) AS delivered_revenue,
       COALESCE(v.order_count, 0) AS order_count
       FROM restaurants r JOIN rev re ON re.restaurant_id = r.restaurant_id 
				       LEFT JOIN vol v ON v.restaurant_id = r.restaurant_id; 
SELECT customer_id, COUNT(DISTINCT restaurant_id) AS rest_count FROM orders GROUP BY customer_id HAVING COUNT(DISTINCT restaurant_id)>3;                                                       
SELECT c.* FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id AND o.order_status='Delivered');  

-- PART H 
WITH rev AS (
     SELECT r.restaurant_id, r.restaurant_name, sum(o.total_amount) AS revenue
     FROM restaurants r LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
     WHERE o.order_status = 'Delivered'
     GROUP BY r.restaurant_id, r.restaurant_name)
SELECT *, RANK() OVER (ORDER BY revenue DESC) AS ranks FROM rev;
WITH spending AS(
     SELECT c.customer_id, c.customer_name, COALESCE(sum(o.total_amount),0) AS amount
     FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
     WHERE order_status = 'Delivered'
     GROUP BY c.customer_id, c.customer_name)
SELECT *, DENSE_RANK() OVER (ORDER BY amount DESC) AS ranking FROM spending;
WITH agent_ranking AS(
     SELECT d.agent_id, d.agent_name, count(order_id) AS order_count
     FROM delivery_agents d  LEFT JOIN orders o ON o.agent_id = d.agent_id
     WHERE order_status = 'Delivered'
     GROUP BY d.agent_id, d.agent_name)
SELECT *,RANK() OVER (ORDER BY order_count DESC) AS delivered_agents FROM agent_ranking;
WITH daily AS (
      SELECT order_date,sum(total_amount) AS revenue 
      FROM orders WHERE order_status= 'Delivered'
      GROUP BY order_date)
SELECT order_date, revenue, sum(revenue) oVER (ORDER BY order_date) AS running_total FROM daily;
WITH three_month_avg AS (
     SELECT DATE_FORMAT(order_date, '%y-%m') AS three_month ,sum(total_amount) AS revenue
     FROM orders
     WHERE order_status ='Delivered' 
     GROUP BY DATE_FORMAT(order_date, '%y-%m'))
SELECT three_month, revenue, avg(revenue) 
OVER (ORDER BY three_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3_month FROM three_month_avg;  
WITH monthly AS (
  SELECT CAST(DATE_FORMAT(order_date, '%Y-%m-01') AS DATE) AS month_start,SUM(total_amount) AS revenue
  FROM orders WHERE order_status = 'Delivered'
  GROUP BY DATE_FORMAT(order_date, '%Y-%m-01'))
SELECT month_start, revenue, LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue FROM monthly;   
WITH monthly AS (
  SELECT CAST(DATE_FORMAT(order_date, '%Y-%m-01') AS DATE) AS month_start,SUM(total_amount) AS revenue
  FROM orders WHERE order_status = 'Delivered'
  GROUP BY DATE_FORMAT(order_date, '%Y-%m-01'))
SELECT month_start, revenue, LEAD(revenue) OVER (ORDER BY month_start) AS next_month_revenue FROM monthly;
WITH rev AS (
  SELECT r.restaurant_id, r.restaurant_name, COALESCE(SUM(o.total_amount), 0) AS revenue
  FROM restaurants r LEFT JOIN orders o
    ON o.restaurant_id = r.restaurant_id AND o.order_status = 'Delivered'
  GROUP BY r.restaurant_id, r.restaurant_name)
SELECT *, ROUND(100 * revenue / NULLIF(SUM(revenue) OVER (), 0), 2) AS revenue_pct FROM rev;
SELECT c.customer_id, c.customer_name,
       MIN(o.order_date) AS first_order_date,
       MAX(o.order_date) AS latest_order_date
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name;     
WITH rev AS (
  SELECT r.restaurant_id, r.restaurant_name, r.city, COALESCE(SUM(o.total_amount), 0) AS revenue
  FROM restaurants r LEFT JOIN orders o
    ON o.restaurant_id = r.restaurant_id AND o.order_status = 'Delivered'
  GROUP BY r.restaurant_id, r.restaurant_name, r.city),
ranked AS (
SELECT *, DENSE_RANK() OVER (PARTITION BY city ORDER BY revenue DESC) AS city_rank FROM rev)
SELECT * FROM ranked WHERE city_rank <= 3;     
                                                     
-- PART I 
SELECT c.customer_id, c.customer_name, SUM(o.total_amount) AS revenue
  FROM customers c JOIN orders o ON o.customer_id = c.customer_id
  WHERE o.order_status = 'Delivered'
  GROUP BY c.customer_id, c.customer_name
  ORDER BY revenue DESC LIMIT 5;
WITH city_rev AS (
  SELECT r.city, SUM(o.total_amount) AS revenue
  FROM restaurants r JOIN orders o ON o.restaurant_id = r.restaurant_id
  WHERE o.order_status = 'Delivered'
  GROUP BY r.city)
SELECT city, revenue, ROUND(100 * revenue / SUM(revenue) OVER (), 2) AS revenue_pct FROM city_rev; 
SELECT city FROM customers
UNION
SELECT city FROM restaurants;
SELECT city FROM customers
INTERSECT
SELECT city FROM restaurants;
SELECT DISTINCT c.city FROM customers c WHERE EXISTS (SELECT 1 FROM restaurants r WHERE r.city = c.city);
SELECT c.* FROM customers c WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id);
WITH rev AS (
    SELECT r.restaurant_id, r.restaurant_name, COALESCE(SUM(o.total_amount), 0) AS revenue
    FROM restaurants r LEFT JOIN orders o
    ON o.restaurant_id = r.restaurant_id AND o.order_status = 'Delivered'
    GROUP BY r.restaurant_id, r.restaurant_name)
SELECT *, ROUND(100 * revenue / NULLIF(SUM(revenue) OVER (), 0), 2) AS revenue_share_pct FROM rev;

-- PART J
SELECT order_id, TIMESTAMPDIFF(MINUTE, TIMESTAMP(order_date, order_time), delivered_at) AS delivery_minutes
      FROM orders WHERE order_status = 'Delivered' 
      AND delivered_at IS NOT NULL;
SELECT d.agent_id, d.agent_name, 
       AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS avg_minutes
       FROM delivery_agents d JOIN orders o ON o.agent_id = d.agent_id
       WHERE o.order_status = 'Delivered' AND o.delivered_at IS NOT NULL
       GROUP BY d.agent_id, d.agent_name;
SELECT d.agent_id, d.agent_name,
       AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS avg_minutes
       FROM delivery_agents d JOIN orders o ON o.agent_id = d.agent_id
       WHERE o.order_status = 'Delivered' AND o.delivered_at IS NOT NULL
       GROUP BY d.agent_id, d.agent_name
	   ORDER BY avg_minutes LIMIT 5;
SELECT order_id, agent_id,
       TIMESTAMPDIFF(MINUTE, TIMESTAMP(order_date, order_time), delivered_at) AS delivery_minutes
       FROM orders WHERE order_status = 'Delivered' AND delivered_at IS NOT NULL
       AND TIMESTAMPDIFF(MINUTE, TIMESTAMP(order_date, order_time), delivered_at) > 45;
SELECT r.restaurant_id, r.restaurant_name,
       AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS avg_minutes
       FROM restaurants r JOIN orders o ON o.restaurant_id = r.restaurant_id
       WHERE o.order_status = 'Delivered' AND o.delivered_at IS NOT NULL
       GROUP BY r.restaurant_id, r.restaurant_name;
SELECT COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) AS cancelled_orders,
       COUNT(*) AS total_orders,
       ROUND(100 * COUNT(CASE WHEN order_status = 'Cancelled' THEN 1 END) / COUNT(*), 2) AS cancellation_rate_pct FROM orders;
SELECT d.agent_id, d.agent_name, d.agent_rating,
       COUNT(o.order_id) AS completed_deliveries,
       AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS avg_delivery_minutes
       FROM delivery_agents d LEFT JOIN orders o
       ON o.agent_id = d.agent_id AND o.order_status = 'Delivered' AND o.delivered_at IS NOT NULL
       GROUP BY d.agent_id, d.agent_name, d.agent_rating
       ORDER BY completed_deliveries DESC;

-- PART K 
SELECT
  COUNT(*) AS total_orders,
  SUM(order_status = 'Delivered') AS delivered_orders,
  SUM(order_status = 'Cancelled') AS cancelled_orders,
  ROUND(100 * SUM(order_status = 'Cancelled') / COUNT(*), 2) AS cancellation_rate_pct,
  SUM(CASE WHEN order_status = 'Delivered' THEN total_amount ELSE 0 END) AS delivered_revenue,
  AVG(CASE WHEN order_status = 'Delivered' THEN total_amount END) AS delivered_aov,
  (SELECT COUNT(*) FROM restaurants WHERE is_active = 'Yes') AS active_restaurants,
  (SELECT COUNT(DISTINCT customer_id)
   FROM orders WHERE order_status = 'Delivered') AS active_customers,
  AVG(CASE WHEN order_status = 'Delivered' AND delivered_at IS NOT NULL
      THEN TIMESTAMPDIFF(MINUTE, TIMESTAMP(order_date, order_time), delivered_at) END) AS avg_delivery_minutes FROM orders;
SELECT r.restaurant_id, r.restaurant_name, SUM(o.total_amount) AS revenue
FROM restaurants r JOIN orders o ON o.restaurant_id = r.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY revenue DESC LIMIT 1;
SELECT r.city, SUM(o.total_amount) AS revenue
FROM restaurants r JOIN orders o ON o.restaurant_id = r.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY r.city ORDER BY revenue DESC LIMIT 1;
SELECT a.agent_id, a.agent_name, COUNT(o.order_id) AS completed_deliveries,
       AVG(TIMESTAMPDIFF(MINUTE, TIMESTAMP(o.order_date, o.order_time), o.delivered_at)) AS avg_minutes,
       a.agent_rating
FROM delivery_agents a JOIN orders o ON o.agent_id = a.agent_id
WHERE o.order_status = 'Delivered' AND o.delivered_at IS NOT NULL
GROUP BY a.agent_id, a.agent_name, a.agent_rating
ORDER BY completed_deliveries DESC, avg_minutes ASC, a.agent_rating DESC
LIMIT 1;