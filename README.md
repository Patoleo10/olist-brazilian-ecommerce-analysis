# Olist Brazilian E-Commerce Data Analysis

## About the Project

For this project, I worked with the Olist Brazilian E-Commerce dataset to explore how an online retail business was performing.

I wanted to go beyond simply writing SQL queries. My goal was to understand what the data could tell us about customers, sales, products, and the overall shopping experience.

I explored the relationships between different datasets, investigated trends, and looked for patterns that could help answer practical business questions Using MySQL.

## Questions I Wanted to Answer

I approached the analysis from five main areas:

- **Customers:** How many customers come back to make another purchase, and how does their spending compare with one-time customers?
- **Sales:** How have sales changed over time? Is growth coming mainly from more orders or higher spending per order?
- **Products:** Which product categories are performing well, and what is happening at the individual product level?
- **Delivery:** How long does it take for customers to receive their orders, and how often are deliveries late?
- **Customer Satisfaction:** Do customers who receive their orders late tend to leave lower review scores?

## Tools Used

- MySQL
- MySQL Workbench
- GitHub

## Dataset

The project uses the public Olist Brazilian E-Commerce dataset. It contains information about orders, customers, payments, products, sellers, reviews, and geographical locations.

I worked with nine CSV datasets:

| Dataset | Records |
|---|---:|
| Customers | 99,441 |
| Geolocation | 1,000,163 |
| Order Items | 112,650 |
| Order Payments | 103,886 |
| Order Reviews | 99,224 |
| Products | 32,951 |
| Sellers | 3,095 |
| Product Category Translation | 71 |
| Orders | 99,441 |

## What I Found

### 1. Customer Behaviour

Out of 96,096 unique customers, only 2,997 (about 3.12%) made more than one purchase.

Interestingly, repeat customers spent an average of R$314.99, almost twice the R$161.82 average for one-time customers.

This made customer retention one of the more interesting areas of the analysis. There is an opportunity to encourage more first-time buyers to return.

### 2. Sales Performance

The total recorded payment value was R$16,008,872.12, across 99,440 orders with payment records. The average order value was R$160.99.

Looking at the period from January 2017 to August 2018, I found that sales growth was driven more by an increase in the number of orders than by an increase in average order value.

November 2017 stood out. Orders increased significantly compared with October, even though average order value actually declined.

This showed me why looking at revenue alone isn't enough. Understanding what is driving the change matters just as much.

### 3. Product Performance

I compared product category performance between October and November 2017 to understand which categories contributed to the increase in sales.

I then took a closer look at the `ferramentas_jardim` category. The analysis showed that much of the increase in order-item activity came from a relatively small group of products.

Interestingly, the average prices of those leading products declined during the same period, even as their activity increased.

This was a useful reminder that higher sales activity doesn't always mean products are selling at higher prices.

### 4. Delivery Performance

I analysed 96,476 orders with valid delivery dates and found that approximately 91.89% arrived on or before their estimated delivery dates.

However, delivery performance differed across customer states. Some states had considerably lower on-time delivery rates than others.

This highlighted the importance of looking beyond the overall delivery average when assessing operational performance.

### 5. Delivery and Customer Satisfaction

One of the clearest findings came from comparing delivery status with customer review scores.

| Delivery Status | Orders | Average Review Score |
|---|---:|---:|
| On time | 88,168 | 4.29 |
| Late | 7,662 | 2.57 |

Orders delivered late had a considerably lower average review score than orders delivered on time.

The difference was 1.72 points, suggesting a strong relationship between delivery delays and customer satisfaction.

This doesn't prove that late delivery is the only reason for lower ratings, but it shows how important delivery performance may be to the customer experience.

## SQL Concepts Practised

Throughout the project, I worked with:

- Data exploration and validation
- INNER JOINs and other multi-table joins
- GROUP BY and aggregate functions
- Common Table Expressions (CTEs)
- CASE statements and conditional aggregation
- Date and time functions
- Window functions
- Percentage change and period comparisons
- Handling missing and incomplete data

More importantly, I practised using these concepts to answer business questions rather than treating SQL as just a collection of commands.

## Repository Structure

```text
olist-brazilian-ecommerce-analysis/
│
├── README.md
│
├── sql/
│   ├── 01_data_exploration.sql
│   ├── 02_customer_analysis.sql
│   ├── 03_sales_analysis.sql
│   ├── 04_product_analysis.sql
│   ├── 05_delivery_analysis.sql
│   └── 06_customer_satisfaction.sql
│
└── documentation/
    ├── project_documentation.md
    └── executive_summary.md
```

## Final Thoughts

This project gave me the opportunity to work with a relatively large, multi-table dataset and approach it from a business perspective.

I learned that getting a query to run is only part of the work. Understanding what the result means, checking whether it makes sense, and knowing what conclusions the data can or cannot support are just as important.

Overall, this project strengthened my ability to use SQL for analysis and turn raw data into findings that have practical business meaning.
