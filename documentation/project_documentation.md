# Olist Brazilian E-Commerce — Project Documentation

## 1. Project Scope

This project uses the Olist Brazilian E-Commerce dataset to investigate the business performance of an online marketplace.

Rather than looking at revenue alone, I wanted to understand a few areas that could affect the business:

- Customer purchasing behaviour
- Sales and revenue trends
- Product and category performance
- Delivery performance
- The relationship between delivery performance and customer satisfaction

The analysis was carried out using MySQL and MySQL Workbench.

## 2. Data Preparation and Structure

The dataset contains nine CSV files, which I loaded into MySQL as raw tables.

| Table | Records |
|---|---:|
| Customers | 99,441 |
| Geolocation | 1,000,163 |
| Order items | 112,650 |
| Order payments | 103,886 |
| Order reviews | 99,224 |
| Products | 32,951 |
| Sellers | 3,095 |
| Product category translation | 71 |
| Orders | 99,441 |

I used `LOAD DATA LOCAL INFILE` to load the CSV files. This gave me more control over the import process after encountering skipped records and column-mapping issues with the import wizard.

### Important table relationships

The analysis relied mainly on these relationships:

- Customers connect to orders through `customer_id`.
- Orders connect to order items through `order_id`.
- Order items connect to products through `product_id`.
- Orders connect to payments and reviews through `order_id`.

One important distinction was the level of detail in each table. An order can contain multiple items, payment records or review records. Joining these tables without considering their different levels of detail can multiply rows and distort totals.

I therefore checked the grain of the data before calculating business metrics.

### Data quality observations

A few issues needed attention during preparation and analysis:

- The review CSV initially produced a loading warning. I investigated the affected text and corrected the import process. The final review table contained 99,224 records.
- Some delivery timestamp fields contained empty strings rather than SQL `NULL` values. I accounted for this when filtering records.
- One order had no matching payment record. This explains why the payment analysis covered 99,440 orders rather than all 99,441 orders.
- September and October 2018 had very few recorded orders compared with the preceding months. I treated these months as incomplete data coverage rather than normal business performance.

## 3. Customer Analysis

### Business question

How many customers made repeat purchases, and how did their spending compare with customers who purchased only once?

### SQL approach

I joined the customers and orders tables using `customer_id`, then grouped purchases using `customer_unique_id`.

This distinction mattered because `customer_id` identifies the customer record associated with an order, while `customer_unique_id` helps identify the same underlying customer across orders.

I used `HAVING` to identify customers with more than one order.

For the spending comparison, I first aggregated payment values at the order level. This prevented multiple payment records for one order from inflating customer spending when the tables were joined.

### Results

| Customer group | Customers | Total spending | Average spending |
|---|---:|---:|---:|
| One-time customers | 93,098 | R$15,064,849.41 | R$161.82 |
| Repeat customers | 2,997 | R$944,022.71 | R$314.99 |

There were 96,096 unique customers in the customer analysis. Approximately 3.12% made repeat purchases.

### Interpretation

Repeat customers represented a small proportion of the customer base, but their average spending was almost twice that of one-time customers.

This suggests that encouraging customers to return could be an important opportunity for the business. However, the dataset does not include acquisition or retention costs, so I cannot determine whether one customer group is more profitable to serve.

## 4. Sales Analysis

### Business question

How did sales perform over time, and was revenue growth driven more by order volume or average order value?

### SQL approach

I used the order payments table to calculate recorded payment value. Since an order could have multiple payment records, I summed payments by `order_id` before calculating order-level metrics.

I then grouped the results by month to compare:

- Total revenue
- Number of orders
- Average order value (AOV)

For date filtering, I used a half-open date range where appropriate. This helped include all records within the intended period without accidentally excluding transactions later in the final day.

### Results

The recorded payment value across orders with payment records was R$16,008,872.12.

There were 99,440 orders with payment records, giving an average order value of R$160.99.

The recorded order dates ranged from September 2016 to October 2018. However, September and October 2018 contained only 16 and 4 orders respectively, compared with 6,512 orders in August 2018. I excluded those unusually sparse months from the main trend interpretation.

Across January 2017 to August 2018, revenue growth appeared to be driven more by order volume than by an increase in average order value.

### November 2017 revenue increase

I compared October and November 2017 to understand the noticeable increase in revenue.

| Metric | October 2017 | November 2017 |
|---|---:|---:|
| Orders | 4,631 | 7,544 |
| Average order value | R$168.36 | R$158.39 |
| Revenue | R$779,677.88 | R$1,194,882.80 |

Orders increased by approximately 62.9%, while AOV decreased by approximately 5.9%. Revenue still increased by approximately 53.3%.

### Interpretation

The increase was primarily associated with a higher number of orders, not higher spending per order. This was an important distinction because revenue growth does not necessarily mean customers are spending more on each purchase.

## 5. Product and Category Analysis

### Business question

Which product categories contributed most to sales, and what changed during the November 2017 increase?

### SQL approach

I joined orders, order items and products to connect purchases with product categories.

I used `SUM(price)` to calculate category revenue. This represents the value of product items and excludes freight charges.

I also used `COUNT(DISTINCT order_id)` when counting orders by category. This was necessary because one order could contain several items from the same category.

For the October-to-November comparison, I examined changes in both absolute values and percentages. Looking at only one of these measures could give an incomplete picture.

### Category findings

Some of the largest category revenue increases between October and November 2017 were:

| Category | October revenue | November revenue | Revenue increase |
|---|---:|---:|---:|
| cama_mesa_banho | R$46,198.00 | R$89,412.54 | R$43,214.54 |
| beleza_saude | R$41,915.72 | R$79,120.40 | R$37,204.68 |
| moveis_decoracao | R$30,227.51 | R$63,223.97 | R$32,996.46 |
| relogios_presentes | R$65,959.53 | R$97,724.57 | R$31,765.04 |
| brinquedos | R$34,633.01 | R$64,320.89 | R$29,687.88 |

The `moveis_decoracao` category had the highest percentage increase among these examples, at approximately 109.16%. However, `cama_mesa_banho` generated the largest absolute revenue increase.

### Category deep dive: ferramentas_jardim

I investigated this category further to understand whether its growth was associated with more products being sold, changes in product prices, or a combination of both.

| Metric | October 2017 | November 2017 |
|---|---:|---:|
| Orders | 214 | 433 |
| Revenue | R$25,978.74 | R$45,972.18 |
| Revenue per order | R$121.40 | R$106.17 |
| Distinct products | 65 | 78 |
| Order-item records | 281 | 550 |

The number of order-item records increased by 269. The four leading products accounted for 204 of that net increase, while the top ten accounted for 254.

The average prices of the four leading products also fell by roughly 9.6% to 12.5%.

### Interpretation

The category's growth was associated with a substantial increase in order activity and order-item records. The lower revenue per order suggests that the increase in order volume did not translate into higher revenue per order.

The price reductions may have contributed to the increase in sales activity, but this analysis does not establish that they caused it.

One important limitation is that the order-items table records item lines, not the actual quantity of units sold. I therefore refer to these as order-item records rather than units.

## 6. Delivery Performance

### Business question

How long did orders take to reach customers, and how reliably did they arrive by the estimated delivery date?

### SQL approach

I used the purchase timestamp, actual delivery timestamp and estimated delivery timestamp from the orders table.

I excluded records without valid actual or estimated delivery timestamps. Since some missing timestamps were stored as empty strings, I filtered those explicitly.

I used `TIMESTAMPDIFF` to calculate delivery duration and compared actual delivery dates with estimated delivery dates to classify orders as on time or late.

### Overall results

| Metric | Result |
|---|---:|
| Orders with valid delivery dates | 96,476 |
| Average delivery duration | 12.09 days |
| Median delivery duration | 10 days |
| On-time orders | 88,649 |
| Late orders | 7,827 |
| On-time delivery rate | 91.89% |
| Late delivery rate | 8.11% |

The minimum delivery duration was zero days. This means the purchase and delivery occurred on the same calendar date; it does not necessarily mean the order was delivered instantly.

### State-level observations

I compared delivery performance across customer states.

Some states had relatively high on-time rates, including RO at 97.12%, AC at 96.25% and AM at 95.86%.

Some of the lower rates included AL at 76.07%, MA at 80.33% and PI at 84.03%.

The results also showed that a longer average delivery time did not always correspond to a lower on-time rate. For example, some states had longer delivery durations but relatively high on-time performance.

### Interpretation

Delivery speed and delivery reliability are related, but they are not the same measure.

An order can take longer to arrive and still be on time if the estimated delivery date allows for that longer journey. This is why I considered both actual delivery duration and performance against the estimated date.

State-level comparisons should also be interpreted with their different order volumes in mind.

## 7. Delivery Performance and Customer Satisfaction

### Business question

Do customers who receive their orders late give lower review scores than customers whose orders arrive on time?

### SQL approach

I connected order reviews to orders using `order_id`.

Because an order could have more than one review record, I first calculated an average review score for each order. I then joined those order-level scores to delivery status and calculated the average score for each group.

This avoided giving extra weight to orders simply because they had multiple review records.

### Results

| Delivery status | Orders | Average review score |
|---|---:|---:|
| On time | 88,168 | 4.29 |
| Late | 7,662 | 2.57 |

The difference in average review score was 1.72 points.

The number of orders here is lower than in the overall delivery analysis because this comparison also required a usable review score for the order.

### Interpretation

Late deliveries were associated with considerably lower average review scores.

This suggests that delivery reliability is an important part of the customer experience. However, this comparison shows an association, not proof that late delivery alone caused the lower scores. Other factors may also influence customer reviews.

## 8. Important SQL Decisions and Concepts

These were some of the SQL techniques and decisions that mattered most during the project:

| Technique or decision | Why it was used |
|---|---|
| `JOIN` | Connected related tables to answer questions across customers, orders, products, payments and reviews. |
| CTEs | Broke longer queries into clear, logical steps. |
| `GROUP BY` | Aggregated records at the level required for each metric. |
| `HAVING` | Filtered grouped results, such as customers with more than one order. |
| `COUNT(DISTINCT ...)` | Prevented multiple item rows from being counted as separate orders. |
| Conditional aggregation | Compared groups and calculated metrics within the same query. |
| Window functions | Supported comparisons and analysis across ordered records. |
| `TIMESTAMPDIFF` | Calculated delivery duration. |
| Date filtering | Kept the analysis within the intended reporting period. |

A recurring lesson was that correct SQL syntax is only part of the work. Understanding what each row represents, and how joins affect the number of rows, is essential for producing reliable results.

## 9. Limitations

There are a few limitations to keep in mind when interpreting the findings:

- The dataset covers a historical period, so the results should not be treated as a description of current marketplace performance.
- September and October 2018 have very limited recorded order activity. The reason for this is not established by the dataset.
- The data does not include customer acquisition or retention costs, so the financial value of repeat customers cannot be measured fully.
- Product category revenue uses item prices and excludes freight.
- Order-item records do not provide a direct measure of units sold.
- The relationship between late delivery and lower review scores does not establish causation.
- State-level delivery comparisons have different sample sizes, which affects how confidently they can be compared.

## 10. Final Reflection

This project helped me move beyond simply writing SQL queries and focus more on what the data can actually tell us.

One of the biggest lessons was the importance of understanding the structure of the data before calculating metrics. A query can run successfully and still produce misleading results if joins multiply records or if an aggregation is performed at the wrong level.

I also learned to look beyond headline figures. For example, revenue growth was driven mainly by order volume rather than AOV, and longer delivery times did not always mean worse on-time performance.

Overall, the project gave me more practice turning business questions into SQL analysis, checking the reliability of results, and explaining what the findings do and do not show.
