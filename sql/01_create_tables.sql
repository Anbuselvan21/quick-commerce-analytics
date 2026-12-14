-- Quick Commerce Analytics: create database and tables (MySQL 8)
-- Dataset: Instacart Market Basket Analysis (Kaggle, 2017)

CREATE DATABASE instacart;
USE instacart;

CREATE TABLE aisles (
  aisle_id INT PRIMARY KEY,
  aisle VARCHAR(100)
);

CREATE TABLE departments (
  department_id INT PRIMARY KEY,
  department VARCHAR(100)
);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(255),
  aisle_id INT,
  department_id INT
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT,
  eval_set VARCHAR(10),
  order_number INT,
  order_dow TINYINT,
  order_hour_of_day TINYINT,
  days_since_prior_order DECIMAL(4,1) NULL
);

CREATE TABLE order_products_train (
  order_id INT,
  product_id INT,
  add_to_cart_order INT,
  reordered TINYINT,
  PRIMARY KEY (order_id, product_id)
);

SHOW TABLES;
