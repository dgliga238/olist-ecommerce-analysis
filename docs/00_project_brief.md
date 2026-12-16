# Olist e-commerce analysis (SQL + Power BI)

## Business problem (draft, yours to edit)
Olist is a Brazilian marketplace that connects small sellers to large online stores.
Its order volume grew fast between 2016 and 2018. Management wants to know:
**where revenue comes from, whether late deliveries hurt customer satisfaction,
and whether customers come back.** You play the analyst who answers with data
and turns the answers into recommendations.

## Analytical questions
**Revenue**
1. How did monthly revenue and order count change over time, and what was the month-over-month growth?
2. Which product categories bring the most revenue, and what share of the total does each have?
3. Which states generate the most revenue, and what is the average order value (AOV) in each?

**Delivery**
4. What share of delivered orders arrived after the estimated date? Which states are worst?
5. How many days does delivery take on average, from purchase to customer?
6. Do late orders get lower review scores than on-time orders? By how much?
   *Statistics section:* test the difference (Welch t-test and Mann-Whitney),
   give a bootstrap 95% CI for the gap in average score, and a chi-square test of late vs. 1-2 star reviews.

**Customers and payments**
7. What share of customers ordered more than once?
8. How do customers pay (type, number of installments), and does that differ for high-value orders?

## Decisions to make 
- **Revenue definition:** `price` + `freight_value` from `order_items`, or `payment_value` from `order_payments`? They don't match exactly. Find out why before choosing.
- **Which orders count:** all orders, or exclude `canceled` / `unavailable`?
- **Time range:** the first and last months are very thin. Keep or cut them?

## Plan
1. Load data into PostgreSQL (`01_setup_olist.sql`) and explore it
2. Write the SQL for each question, one at a time
3. Excel monthly sales report from SQL output (Pivot Tables, XLOOKUP, conditional formatting, charts, one KPI sheet)
5. Power BI dashboard with DAX measures
6. GitHub README: problem, questions, data, cleaning, method, findings, recommendations, limitations

## Data
Olist, "Brazilian E-Commerce Public Dataset by Olist", Kaggle:
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
(~100k orders, 2016-2018, 9 CSV files). Check the license on the page and credit Olist in the README.
