-- Run this once against your local MySQL server:
--   mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS plantshop;
USE plantshop;

CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  light VARCHAR(255),
  price DECIMAL(10,2) NOT NULL,
  emoji VARCHAR(10),
  stock INT DEFAULT 100
);

CREATE TABLE IF NOT EXISTS carts (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id VARCHAR(64) UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cart_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cart_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  UNIQUE KEY unique_cart_product (cart_id, product_id),
  FOREIGN KEY (cart_id) REFERENCES carts(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  session_id VARCHAR(64) NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  status VARCHAR(32) DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL,
  price_at_purchase DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  FOREIGN KEY (product_id) REFERENCES products(id)
);

INSERT INTO products (name, light, price, emoji, stock) VALUES
('Fiddle Leaf Fig', 'Bright, indirect', 42.00, '🌿', 100),
('Snake Plant', 'Low to bright', 24.00, '🪴', 100),
('Pothos, Marble Queen', 'Low to medium', 18.00, '🍃', 100),
('Monstera Deliciosa', 'Bright, indirect', 38.00, '🌱', 100),
('ZZ Plant', 'Low light OK', 29.00, '🌵', 100),
('Calathea Orbifolia', 'Medium, indirect', 33.00, '🍀', 100);
