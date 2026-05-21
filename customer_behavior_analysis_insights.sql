-- =====================================================
-- Customer Behavior Analysis Queries
-- This file analyzes customer behavior, product performance, sales trends, payments, shipments, and revenue.
-- =====================================================
USE amazon_customers_behavior;
-- =====================================================
-- 1. Customer Engagement Analysis
-- Analyze customer activity based on number of orders and interaction level.
-- =====================================================

-- Most active customers based on number of orders
SELECT 
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_orders DESC
LIMIT 10;

-- Least active customers based on number of orders
SELECT 
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_orders ASC
LIMIT 10;

-- Customers with repeated purchases
SELECT 
    customer_id,
    COUNT(order_id) AS repeated_orders
FROM Orders
GROUP BY customer_id
HAVING repeated_orders > 3
ORDER BY repeated_orders DESC;

-- Inactive customers based on last order date
SELECT 
    c.customer_id,
    c.full_name,
    MAX(o.order_date) AS last_order
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY last_order ASC;


-- =====================================================
-- 2. Customer Demographic Analysis
-- Analyze purchasing behavior based on customer gender and age groups.
-- =====================================================

-- Purchase behavior by gender
SELECT 
    c.gender,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.gender;

-- Purchase behavior by age group
SELECT 
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        ELSE '46+'
    END AS age_group,
    COUNT(order_id) AS total_orders
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY age_group
ORDER BY total_orders DESC;


-- =====================================================
-- 3. Product Interaction Analysis
-- Analyze product demand, sales quantity, ratings, and customer feedback.
-- =====================================================

-- Most purchased products
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity
FROM Order_Items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC
LIMIT 10;

-- Lowest purchased products
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity
FROM Order_Items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity ASC
LIMIT 10;

-- Highest rated products
SELECT 
    p.product_name,
    AVG(r.rating) AS avg_rating
FROM Product_Reviews r
JOIN Products p ON r.product_id = p.product_id
GROUP BY p.product_name
ORDER BY avg_rating DESC
LIMIT 10;

-- High-performing products based on rating and sales
SELECT 
    p.product_name,
    AVG(r.rating) AS avg_rating,
    SUM(oi.quantity) AS total_sold
FROM Products p
JOIN Product_Reviews r ON p.product_id = r.product_id
JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY avg_rating DESC, total_sold DESC
LIMIT 10;

-- Products with the most negative reviews
SELECT 
    p.product_name,
    COUNT(*) AS negative_reviews
FROM Product_Reviews r
JOIN Products p ON r.product_id = p.product_id
WHERE r.rating <= 2
GROUP BY p.product_name
ORDER BY negative_reviews DESC
LIMIT 10;

-- Products with low customer interaction
SELECT 
    p.product_name,
    COUNT(oi.order_item_id) AS total_orders
FROM Products p
LEFT JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_orders ASC
LIMIT 10;


-- =====================================================
-- 4. Customer Satisfaction Analysis
-- Analyze customer feedback and satisfaction using product reviews and ratings.
-- =====================================================

-- Customers who submitted the most reviews
SELECT 
    c.full_name,
    COUNT(r.review_id) AS total_reviews
FROM Customers c
JOIN Product_Reviews r ON c.customer_id = r.customer_id
GROUP BY c.full_name
ORDER BY total_reviews DESC
LIMIT 10;

-- Customer review sentiment analysis
SELECT 
    CASE
        WHEN rating >= 4 THEN 'Positive'
        WHEN rating = 3 THEN 'Neutral'
        ELSE 'Negative'
    END AS review_sentiment,
    COUNT(*) AS total_reviews
FROM Product_Reviews
GROUP BY review_sentiment
ORDER BY total_reviews DESC;

-- Customers with the most negative reviews
SELECT 
    c.full_name,
    COUNT(*) AS negative_reviews
FROM Product_Reviews r
JOIN Customers c ON r.customer_id = c.customer_id
WHERE r.rating <= 2
GROUP BY c.full_name
ORDER BY negative_reviews DESC
LIMIT 10;

-- Customers without reviews
SELECT 
    c.customer_id,
    c.full_name
FROM Customers c
LEFT JOIN Product_Reviews r ON c.customer_id = r.customer_id
WHERE r.review_id IS NULL;


-- =====================================================
-- 5. Purchase Trend Analysis
-- Analyze customer purchasing activity over time.
-- =====================================================

-- Monthly purchase activity
SELECT 
    DATE_FORMAT(order_date, '%Y-%m') AS purchase_month,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_sales
FROM Orders
GROUP BY purchase_month
ORDER BY purchase_month;


-- =====================================================
-- 6. Payment Analysis
-- Analyze customer payment preferences.
-- =====================================================

-- Most preferred payment methods
SELECT 
    payment_method,
    COUNT(*) AS total_usage
FROM Payments
GROUP BY payment_method
ORDER BY total_usage DESC;


-- =====================================================
-- 7. Shipment Analysis
-- Analyze delivery performance and shipment status.
-- =====================================================

-- Shipment status distribution
SELECT 
    delivery_status,
    COUNT(*) AS total_shipments
FROM Shipments
GROUP BY delivery_status
ORDER BY total_shipments DESC;

-- Average delivery time
SELECT 
    AVG(DATEDIFF(delivery_date, shipment_date)) AS avg_delivery_days
FROM Shipments;


-- =====================================================
-- 8. Inventory & Stock Analysis
-- Analyze product stock levels and identify high-demand low-stock products.
-- =====================================================

-- High-demand low-stock products
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_sold,
    p.stock_quantity
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_name, p.stock_quantity
HAVING stock_quantity < 20
ORDER BY total_sold DESC;


-- =====================================================
-- 9. Customer Retention Analysis
-- Analyze one-time customers versus returning customers.
-- =====================================================

-- Customer retention analysis
SELECT 
    CASE
        WHEN order_count = 1 THEN 'One-time Customers'
        ELSE 'Returning Customers'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT customer_id, COUNT(order_id) AS order_count
    FROM Orders
    GROUP BY customer_id
) AS customer_orders
GROUP BY customer_type;


-- =====================================================
-- 10. Revenue Analysis
-- Analyze sales revenue, high-value customers, and average order value.
-- =====================================================

-- Highest revenue generating products
SELECT 
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM Order_Items oi
JOIN Products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_revenue DESC
LIMIT 10;

-- High-value customers
SELECT 
    c.customer_id,
    c.full_name,
    SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING total_spent > 5000
ORDER BY total_spent DESC;

-- Average order value
SELECT 
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM Orders;

-- Customer segmentation based on spending level
SELECT 
    c.customer_id,
    c.full_name,
    SUM(o.total_amount) AS total_spent,
    CASE
        WHEN SUM(o.total_amount) >= 5000 THEN 'High Value'
        WHEN SUM(o.total_amount) BETWEEN 2000 AND 4999 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_spent DESC;

-- Customers at risk based on old last purchase date
SELECT 
    c.customer_id,
    c.full_name,
    MAX(o.order_date) AS last_purchase_date
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
HAVING last_purchase_date < '2025-06-01'
ORDER BY last_purchase_date ASC;

-- Revenue contribution by customer
SELECT 
    c.customer_id,
    c.full_name,
    SUM(o.total_amount) AS customer_revenue,
    ROUND(
        SUM(o.total_amount) / (SELECT SUM(total_amount) FROM Orders) * 100, 2
    ) AS revenue_percentage
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY customer_revenue DESC
LIMIT 10;

-- Return rate by delivery status
SELECT 
    delivery_status,
    COUNT(*) AS total_shipments,
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM Shipments) * 100, 2) AS percentage
FROM Shipments
GROUP BY delivery_status
ORDER BY percentage DESC;

-- Average spending per customer
SELECT 
    c.customer_id,
    c.full_name,
    ROUND(AVG(o.total_amount), 2) AS avg_order_value,
    COUNT(o.order_id) AS total_orders
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY avg_order_value DESC
LIMIT 10;

-- Products with high sales but low ratings
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_sold,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
JOIN Product_Reviews r ON p.product_id = r.product_id
GROUP BY p.product_name
HAVING total_sold >= 20 AND avg_rating < 3
ORDER BY total_sold DESC;

-- Best customers by engagement score
SELECT 
    c.customer_id,
    c.full_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.review_id) AS total_reviews,
    ROUND(SUM(o.total_amount), 2) AS total_spent,
    (
        COUNT(DISTINCT o.order_id) * 2 +
        COUNT(DISTINCT r.review_id) * 1 +
        SUM(o.total_amount) / 1000
    ) AS engagement_score
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
LEFT JOIN Product_Reviews r ON c.customer_id = r.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY engagement_score DESC
LIMIT 10;