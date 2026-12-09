WITH items AS (
  SELECT o.user_id, o.order_id, o.order_dow, op.reordered,
         p.product_name, d.department
  FROM 'data/orders.csv' o
  JOIN 'data/order_products__prior.csv' op USING (order_id)
  JOIN 'data/products.csv' p USING (product_id)
  JOIN 'data/departments.csv' d USING (department_id)
),
user_orders AS (
  SELECT user_id,
         COUNT(*) AS n_orders,
         AVG(days_since_prior_order) AS avg_days_between
  FROM 'data/orders.csv'
  WHERE eval_set = 'prior'
  GROUP BY user_id
),
user_items AS (
  SELECT user_id,
         COUNT(*) * 1.0 / COUNT(DISTINCT order_id) AS avg_basket_size,
         AVG(reordered) AS reorder_ratio,
         AVG((product_name ILIKE '%organic%')::INT) AS organic_ratio,
         AVG((department = 'produce')::INT) AS produce_share,
         AVG((department = 'snacks')::INT) AS snacks_share,
         AVG((department = 'frozen')::INT) AS frozen_share,
         AVG((order_dow IN (0,1))::INT) AS weekend_share
  FROM items
  GROUP BY user_id
)
SELECT * FROM user_orders JOIN user_items USING (user_id);