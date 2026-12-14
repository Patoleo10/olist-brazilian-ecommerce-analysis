# Olist Brazilian E-Commerce — Project Documentation

## 1. Project Background

For my second SQL portfolio project, I decided to work with the Olist Brazilian E-Commerce dataset.

Unlike my previous retail sales project, this dataset contains several related tables covering different parts of an e-commerce business. It includes information about customers, orders, payments, products, sellers, deliveries, and customer reviews.

I wanted to use this opportunity to work with a larger, more realistic dataset and understand how the different parts of an online retail business fit together.

Rather than focusing only on writing SQL queries, I approached the project with business questions in mind. I wanted to understand customer purchasing behaviour, identify sales trends, investigate product performance, and see how delivery experiences relate to customer satisfaction.

**Tools used:** MySQL, MySQL Workbench and GitHub.

## 2. Dataset and Preparation

The project uses nine CSV files from the Olist Brazilian E-Commerce dataset. I imported them into MySQL and created corresponding raw tables for analysis.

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

Before starting the analysis, I checked the imported tables, reviewed record counts, and investigated data quality issues encountered during the import process.

One issue occurred while importing the reviews dataset, where a formatting problem affected the initial import. I corrected the import process and confirmed that the final table contained 99,224 records without import warnings.

I also paid attention to how the tables relate to one another. For example, an order can contain multiple order items and payment records, so joining these tables without first considering their level of detail can produce misleading totals.

This became an important consideration throughout the project.

---

## 3. Customer Analysis

### Business question

How many customers return to make additional purchases, and how does their spending compare with customers who purchase only once?

I started by examining the relationship between `customer_id` and `customer_unique_id`.

The distinction matters because a customer can have different customer records across orders, while `customer_unique_id` identifies the underlying customer.

After connecting the customers and orders tables, I identified 96,096 unique customers.

Of these, 2,997 had made more than one purchase.

<text>⭐ **Key finding: Only approximately 3.12% of unique customers made repeat purchases.**</text>

I then investigated how much repeat customers spent compared with one-time customers. Since an order can have multiple payment records, I first aggregated payment values by `order_id` before joining the results to the customer data. This prevented payment rows from multiplying customer spending during the analysis.

The results were:

| Customer Segment | Customers | Total Spending | Average Spending |
|---|---:|---:|---:|
| One-time customers | 93,098 | R$15,064,849.41 | R$161.82 |
| Repeat customers | 2,997 | R$944,022.71 | R$314.99 |

### What this tells us

Although repeat customers represent a small part of the customer base, their average spending is almost twice that of one-time customers.

One-time customers account for much more total spending because there are considerably more of them.

This suggests an opportunity to improve customer retention and encourage more first-time buyers to return. However, the analysis does not include acquisition or retention costs, so it cannot establish which strategy would be more profitable.

**Customer analysis completed.**

---

## 4. Sales Analysis

### Business question

How is sales performance changing over time, and is revenue growth driven more by order volume or average order value?

I used the payment dataset to calculate total recorded payment value and average order value.

Because the payment table contains multiple records for some orders, I first summed payment values by `order_id`. I then used the resulting order-level totals to calculate the overall figures.

The results were:

- Total recorded payment value: **R$16,008,872.12**
- Orders with payment records: **99,440**
- Average order value: **R$160.99**

The orders table contains 99,441 records, while the payment aggregation contains 99,440 distinct orders. This difference comes from one order without a matching payment record. I therefore based the payment and AOV calculations on the 99,440 orders with payment records.

### Sales trends over time

I examined monthly sales performance using the order purchase timestamp.

One thing that stood out was the sharp decline in recorded activity after August 2018:

| Month | Orders |
|---|---:|
| August 2018 | 6,512 |
| September 2018 | 16 |
| October 2018 | 4 |

Given how different these figures are from the preceding months, I treated September and October 2018 as incomplete periods rather than interpreting them as normal business performance.

For the main growth analysis, I focused on January 2017 to August 2018.

### What drove revenue growth?

I compared monthly revenue, order volume, and average order value to understand what was contributing most to changes in sales.

The overall pattern showed that order volume increased more significantly than average order value. This suggested that revenue growth was driven primarily by an increase in the number of orders.

November 2017 provided a particularly clear example.

| Metric | October 2017 | November 2017 |
|---|---:|---:|
| Orders | 4,631 | 7,544 |
| Average Order Value | R$168.36 | R$158.39 |
| Revenue | R$779,677.88 | R$1,194,882.80 |

Orders increased by approximately 62.9%, while average order value declined by approximately 5.9%. Revenue nevertheless increased by approximately 53.3%.

### What this tells us

The November increase was not driven by customers spending more per order. It was mainly the result of more orders being placed.

This was an important part of the analysis because looking at revenue alone would not explain what was actually behind the increase.

**Sales analysis completed.**

---

## 5. Product Category and Product-Level Analysis

### Business question

Which product categories contributed most to the increase in sales, and what was happening at the individual product level?

I connected the orders, order items, and products tables to examine category performance.

For the comparison, I focused on October and November 2017, a period in which overall sales increased considerably.

I compared category revenue and order activity to identify which categories contributed to the change.

Some notable increases in category revenue were:

| Product Category | October Revenue | November Revenue | Revenue Increase |
|---|---:|---:|---:|
| cama_mesa_banho | R$46,198.00 | R$89,412.54 | R$43,214.54 |
| beleza_saude | R$41,915.72 | R$79,120.40 | R$37,204.68 |
| moveis_decoracao | R$30,227.51 | R$63,223.97 | R$32,996.46 |
| relogios_presentes | R$65,959.53 | R$97,724.57 | R$31,765.04 |
| brinquedos | R$34,633.01 | R$64,320.89 | R$29,687.88 |

I also compared the percentage increase in category revenue. This was useful because a category with a smaller starting revenue could experience a larger percentage increase than a category with a higher starting revenue.

For the analysis, I used `COUNT(DISTINCT order_id)` when counting orders by category. This was necessary because one order could contain several items, potentially belonging to the same or different categories.

### A closer look at ferramentas_jardim

After the category comparison, I investigated the `ferramentas_jardim` category in more detail.

The number of orders increased from 214 in October to 433 in November, an increase of approximately 102.3%.

However, revenue increased by approximately 76.96%, from R$25,978.74 to R$45,972.18.

This meant revenue per order declined from approximately R$121.40 to R$106.17.

I wanted to understand what might be behind this difference, so I looked at individual product activity.

| Metric | October 2017 | November 2017 |
|---|---:|---:|
| Orders | 214 | 433 |
| Revenue | R$25,978.74 | R$45,972.18 |
| Distinct products sold | 65 | 78 |
| Order-item records | 281 | 550 |

The increase in order-item records was particularly interesting. A relatively small group of products accounted for most of the net increase in these records.

The top four products alone contributed approximately 75.8% of the net increase, while the top ten contributed approximately 94.4%.

I also noticed that the average prices of the four leading products declined between October and November, despite their increased activity.

### What this tells us

The growth in this category was not evenly distributed across all products. Much of the increased activity came from a small group of products.

The lower average prices may have contributed to the increase in purchasing activity, but the analysis does not establish that price reductions caused the increase.

It also reinforced the importance of distinguishing between order-item records and units sold. The dataset does not provide a conventional quantity column in the order items table, so counting those records should not be interpreted as counting individual units.

**Product analysis completed.**

---

## 6. Delivery Performance Analysis

### Business question

How long does it take for customers to receive their orders, and how reliably are orders delivered within their estimated delivery dates?

For this section, I used the purchase timestamp, actual delivery timestamp, and estimated delivery timestamp from the orders table.

I first calculated the number of days between purchase and actual delivery for orders with valid delivery timestamps.

The results were:

| Metric | Result |
|---|---:|
| Orders analysed | 96,476 |
| Average delivery duration | 12.09 days |
| Median delivery duration | 10 days |
| Shortest delivery duration | 0 days |
| Longest delivery duration | 209 days |

I used the median alongside the average because a small number of orders with unusually long delivery durations can influence the average.

### On-time delivery performance

Next, I compared actual delivery dates with estimated delivery dates.

An order was classified as on time if it arrived on or before its estimated delivery date. Otherwise, it was classified as late.

The results were:

| Delivery Status | Orders | Percentage |
|---|---:|---:|
| On time | 88,649 | 91.89% |
| Late | 7,827 | 8.11% |
| Total | 96,476 | 100% |

<text>⭐ **Key finding: Approximately 91.89% of the analysed orders were delivered on time.**</text>

### Differences across customer states

I also compared delivery performance across Brazilian states.

Some states recorded considerably higher on-time delivery rates than others.

A few examples from the analysis:

| State | Orders | On-time Orders | On-time Rate |
|---|---:|---:|---:|
| RO | 243 | 236 | 97.12% |
| AC | 80 | 77 | 96.25% |
| AM | 145 | 139 | 95.86% |
| PR | 4,923 | 4,677 | 95.00% |
| AL | 397 | 302 | 76.07% |
| MA | 717 | 576 | 80.33% |
| PI | 476 | 400 | 84.03% |

I also looked at average actual delivery duration by state.

Some states with longer average delivery times still recorded relatively high on-time delivery rates. For example, AM and AP had longer average delivery durations but also had generous estimated delivery windows.

This highlighted an important distinction: delivering quickly and delivering within the promised timeframe are not the same thing.

### What this tells us

Overall delivery performance was strong, but there were clear differences across states.

The results suggest that delivery operations could benefit from closer investigation in states with weaker on-time performance, particularly AL and MA.

However, state-level order volumes vary, so smaller samples should be interpreted with care.

**Delivery analysis completed.**

---

## 7. Delivery Performance and Customer Satisfaction

### Business question

Do customers who receive their orders late tend to give lower review scores?

For the final analysis, I connected the orders and reviews tables using `order_id`.

Some orders had multiple review records, so I first calculated the average review score for each order. I then compared those order-level scores across on-time and late deliveries.

I excluded orders without the required actual and estimated delivery dates.

The results were:

| Delivery Status | Orders | Average Review Score |
|---|---:|---:|
| On time | 88,168 | 4.29 |
| Late | 7,662 | 2.57 |

<text>⭐ **Key finding: Late deliveries had an average review score 1.72 points lower than on-time deliveries.**</text>

### What this tells us

The difference is substantial and suggests a strong relationship between delivery delays and customer satisfaction.

Customers whose orders arrived late tended to leave considerably lower review scores than customers who received their orders on time.

This does not prove that late delivery was the only reason for lower ratings. Other factors, such as product quality or customer service, could also influence reviews.

Nevertheless, the result highlights delivery reliability as an important part of the customer experience.

**Customer satisfaction analysis completed.**

---

## 8. Overall Findings and Business Implications

Looking across the different sections, a few important themes emerged.

**Customer retention is an opportunity.** Only a small proportion of customers made repeat purchases, yet repeat customers spent considerably more on average. Encouraging more customers to return could be worth investigating.

**Sales growth was largely volume-driven.** The increase in revenue over the main analysis period came primarily from more orders rather than higher average order value.

**Product growth was concentrated.** The product-level investigation showed that a relatively small group of products accounted for much of the increase in order-item activity within the selected category.

**Delivery reliability matters.** Although most analysed orders arrived on time, performance varied across states. Late deliveries were also associated with substantially lower customer review scores.

Taken together, these findings suggest that customer retention, product performance, and delivery reliability are useful areas for further business attention.

---

## 9. Limitations and Considerations

There are a few things worth keeping in mind when interpreting the results.

- **Incomplete final months:** September and October 2018 had unusually low order counts compared with August 2018. I treated these months as incomplete periods and excluded them from the main sales trend comparison.
- **Missing payment record:** One order in the orders table did not have a matching payment record. Payment totals and average order value were therefore calculated using the 99,440 orders with payment records.
- **Revenue is not profit:** Payment value and product price do not account for all business costs, so the analysis does not establish profitability.
- **Product quantity:** The order items table does not contain a conventional quantity field. Order-item record counts should not be interpreted as units sold.
- **Association is not causation:** The relationship between late deliveries and lower review scores does not prove that delivery delays alone caused lower satisfaction.
- **Different sample sizes:** State-level comparisons should be interpreted with care because the number of orders differs considerably between states.

These limitations helped me avoid drawing conclusions that the available data could not support.

---

## 10. SQL Skills Practised

Throughout the project, I worked with several SQL concepts and applied them to practical analytical questions.

These included:

- Exploring and validating raw datasets.
- Joining multiple related tables.
- Aggregating data using `GROUP BY` and aggregate functions.
- Using Common Table Expressions (CTEs) to organise complex queries.
- Conditional aggregation with `CASE`.
- Working with dates and timestamps.
- Calculating averages, percentages, and percentage changes.
- Comparing performance across time periods and categories.
- Analysing data at customer, order, category, and product levels.
- Handling missing values and avoiding misleading aggregations.

More importantly, I practised thinking about what each query was supposed to answer, checking whether the results made sense, and connecting the findings to business questions.

---

## 11. Final Reflection

This project gave me the opportunity to work with a larger dataset containing multiple related tables and a variety of business information.

One of the biggest lessons for me was that writing a query is only part of the analytical process. Understanding how the tables relate, choosing the correct level of aggregation, checking the results, and interpreting what they mean are just as important.

I also became more aware of how easily a technically valid query can produce misleading results if the relationships between tables or the meaning of a metric are not properly considered.

Overall, this project helped me build on my SQL skills and, more importantly, improve the way I approach data analysis: start with a question, investigate the data, validate the findings, and explain what they mean.
