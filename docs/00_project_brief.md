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
- **Revenue definition:** 
Revenue = price + freight from order_items. It matches the payments total for 99.75% of orders (249 of 98,665 differ by more than 1, likely vouchers or installment interest). Items are used because revenue must be split by product category (Q2), and payments only exist per order.
- **Which orders count:** 
I count only orders with status delivered (96,478 of 99,441, 97.0%), because revenue should reflect completed sales. I exclude canceled and unavailable orders (1,234, 1.2%), which never completed, and orders still in progress when the data was extracted (shipped, invoiced, processing, created, approved: 1,729, 1.7%), whose outcome is unknown. Using delivered orders also keeps the revenue, delivery and review analyses on the same set of orders.
- **Time range:** 
 I will analyze orders from January 2017 to August 2018. The 2016 data looks like a launch phase (only 329 orders in 3 months, none in November), and September–October 2018 have just 20 orders because the data extract ends there. Excluding them removes 0.4% of orders and leaves 20 complete, comparable months.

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
