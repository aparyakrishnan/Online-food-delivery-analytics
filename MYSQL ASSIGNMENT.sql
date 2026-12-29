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
is_active TINYINT);

CREATE TABLE orders(
order_id INT,
customer_id INT, 
restaurant_id INT, 
agent_id INT, 
order_date VARCHAR(30),
order_time VARCHAR(20), 
order_status VARCHAR(30), 
item_count INT, 
subtotal DECIMAL(10,2), 
discount DECIMAL(10,2), 
delivery_fee DECIMAL(10,2), 
total_amount DECIMAL(10,2), 
payment_method VARCHAR(30), 
delivered_at VARCHAR(30));

SELECT * FROM customers;
SELECT * FROM delivery_agents;
SELECT * FROM orders;
SELECT * FROM restaurants;
-- The relationship between four tables are 

SELECT * FROM customers LIMIT 10;
SELECT * FROM delivery_agents LIMIT 10;
SELECT * FROM restaurants LIMIT 10;
SELECT * FROM orders LIMIT 10;
SELECT count(*) FROM customers;
SELECT count(*) FROM delivery_agents;
SELECT count(*) FROM restaurants;
SELECT count(*) FROM orders;
-- the columns in order tabe are 
SELECT * FROM orders WHERE order_id IS NULL OR 
                           customer_id IS NULL OR 
                           restaurant_id IS NULL OR 
                           agent_id IS NULL OR 
                           order_date IS NULL OR 
                           total_amount IS NULL ;