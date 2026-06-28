# 1. Cписок клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, количество всех операций по клиенту за период;информацию в разрезе месяцев:
SELECT
    c.ID_client,
    ROUND(AVG(t.Sum_payment),2) AS avg_check,
    ROUND(SUM(t.Sum_payment)/12,2) AS avg_month_sum,
    COUNT(*) AS operations_cnt
FROM customers c
JOIN transactions t
ON c.ID_client=t.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY c.ID_client
HAVING COUNT(DISTINCT DATE_FORMAT(t.date_new,'%Y-%m'))=12;

# 2.a Cредняя сумма чека в месяц;
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
ROUND(AVG(Sum_payment),2) AS avg_check
FROM transactions
GROUP BY month
ORDER BY month;

# 2.b Cреднее количество операций в месяц;
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(*) AS operations_count
FROM transactions
GROUP BY month
ORDER BY month;

# 2.c Cреднее количество клиентов, которые совершали операции;
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(DISTINCT ID_client) AS clients_count
FROM transactions
GROUP BY month
ORDER BY month;

# 2.d Долю от общего количества операций за год и долю в месяц от общей суммы операций;
SELECT DATE_FORMAT(date_new,'%Y-%m') AS month,
COUNT(*) AS operations,
ROUND(
COUNT(*)*100/
(SELECT COUNT(*) FROM transactions),
2) AS operations_percent,
ROUND(
SUM(Sum_payment)*100/
(SELECT SUM(Sum_payment) FROM transactions),
2) AS payment_percent

FROM transactions
GROUP BY month
ORDER BY month;

# 2.e Вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
SELECT DATE_FORMAT(t.date_new,'%Y-%m') AS month,
c.Gender,
COUNT(DISTINCT t.ID_client) AS clients,
ROUND(
SUM(t.Sum_payment),
2) AS total_sum,
ROUND(
SUM(t.Sum_payment)*100/
SUM(SUM(t.Sum_payment)) OVER(PARTITION BY DATE_FORMAT(t.date_new,'%Y-%m')),
2) AS percent_sum
FROM transactions t
JOIN customers c
ON t.ID_client=c.ID_client

GROUP BY month,c.Gender
ORDER BY month,c.Gender;

# 3. Возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.
SELECT
CASE
WHEN age IS NULL THEN 'NA'
WHEN age<20 THEN '<20'
WHEN age BETWEEN 20 AND 29 THEN '20-29'
WHEN age BETWEEN 30 AND 39 THEN '30-39'
WHEN age BETWEEN 40 AND 49 THEN '40-49'
WHEN age BETWEEN 50 AND 59 THEN '50-59'
WHEN age BETWEEN 60 AND 69 THEN '60-69'
ELSE '70+'
END AS age_group,

COUNT(*) AS operations,

ROUND(SUM(t.Sum_payment),2) AS total_sum,

ROUND(AVG(t.Sum_payment),2) AS avg_check

FROM customers c
JOIN transactions t
ON c.ID_client=t.ID_client

GROUP BY age_group
ORDER BY age_group;

