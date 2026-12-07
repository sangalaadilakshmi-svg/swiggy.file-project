1. As per data how many cities is Swiggy operating in ?
select count(distinct city)from swiggy;
---------------------------------------------------------------------------------------------------------
2.How many restaurants are registered with Swiggy?
select count(restaurant) from swiggy;
---------------------------------------------------------------------------------------------------------
3. Calculate average price overall for Swiggy and rounding average prices to 2 decimal
places
select round(avg(price),2) as average_price from swiggy;
-------------------------------------------------------------------------------------------------------------------
--4.Calculate average price for each city
select city,round(avg(price),2) as average_price from swiggy
group by city ;
-------------------------------------------------------------------------
5. Select top 20 based on highest average priced restaurant
SELECT
    restaurant,
    ROUND(AVG(price), 2) AS average_price
FROM swiggy
GROUP BY restaurant
ORDER BY average_price DESC
LIMIT 20;
-------------------------------------------------------------------------------------------
6. Which are the top 3 restaurants in each city?
SELECT city, restaurant, avg_ratings, rnk
FROM (
    SELECT city,
           restaurant,
           avg_ratings,
           ROW_NUMBER() OVER (PARTITION BY city ORDER BY avg_ratings DESC, total_ratings DESC) AS rnk
    FROM swiggy
) t
WHERE rnk <= 3
ORDER BY city, rnk;

---------------------------------------------------------------------------------------------------------
7. Which restaurants outperform their city average ratings?
SELECT city, restaurant, avg_ratings, city_avg
FROM (
    SELECT city,
           restaurant,
           avg_ratings,
           ROUND(AVG(avg_ratings) OVER (PARTITION BY city), 2) AS city_avg
    FROM swiggy
) t
WHERE avg_ratings > city_avg
ORDER BY city, avg_ratings DESC;
------------------------------------------------------------------------------------------------------
8. Which cuisines are most preferred across cities?
SELECT food_type, SUM(total_ratings) AS total_ratings_count
FROM swiggy
GROUP BY food_type
ORDER BY total_ratings_count DESC
LIMIT 10;
--------------------------------------------------------------------------------------------------
9. Do higher-priced restaurants receive better ratings?
SELECT price_group,
       MIN(price) AS min_price,
       MAX(price) AS max_price,
       ROUND(AVG(avg_ratings), 2) AS avg_rating
FROM (
    SELECT price, avg_ratings,
           NTILE(4) OVER (ORDER BY price) AS price_group
    FROM swiggy
) t
GROUP BY price_group
ORDER BY price_group;
-----------------------------------------------------------------------------------------------
10. Which areas have the highest customer demand?
SELECT city, area, SUM(total_ratings) AS demand
FROM swiggy
GROUP BY city, area
ORDER BY demand DESC
LIMIT 10;
------------------------------------------------------------------------------------------------
11. Which restaurants provide the best value for money?
SELECT restaurant, city, price, avg_ratings,
       ROUND(avg_ratings / price, 4) AS value_score
FROM swiggy
WHERE price > 0 AND total_ratings >= 100
ORDER BY value_score DESC
LIMIT 20;
------------------------------------------------------------------------------------------------------
12. Which restaurants are hidden gems based on ratings and reviews?
SELECT restaurant, city, avg_ratings, total_ratings
FROM swiggy
WHERE avg_ratings >= 4.3
  AND total_ratings < (SELECT AVG(total_ratings) FROM swiggy)
ORDER BY avg_ratings DESC, total_ratings ASC;
-----------------------------------------------------------------------------------------------------------
13. How does delivery time impact customer satisfaction?
SELECT CASE WHEN delivery_time < 30 THEN 'Under 30 min'
            WHEN delivery_time <= 45 THEN '30-45 min'
            ELSE 'Over 45 min' END AS delivery_group,
       COUNT(*) AS restaurants,
       ROUND(AVG(avg_ratings), 2) AS avg_rating
FROM swiggy
GROUP BY delivery_group
ORDER BY MIN(delivery_time);
------------------------------------------------------------------------------------------------
14. Which cities contribute the most to total customer engagement?
SELECT city,
       SUM(total_ratings) AS engagement,
       ROUND(100.0 * SUM(total_ratings) / SUM(SUM(total_ratings)) OVER (), 2) AS pct_share
FROM swiggy
GROUP BY city
ORDER BY engagement DESC;
---------------------------------------------------------------------------------------------------------
15. Which restaurants belong to the top 20% by popularity?
SELECT restaurant, city, total_ratings
FROM (
    SELECT restaurant, city, total_ratings,
           NTILE(5) OVER (ORDER BY total_ratings DESC) AS grp
    FROM swiggy
) t
WHERE grp = 1
ORDER BY total_ratings DESC;