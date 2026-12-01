# 🎲 Breaking Games | E-Commerce & Marketing Analytics

### SQL & Database Architecture Externship | Extern

An end-to-end analytics project transforming e-commerce transactions, customer checkout behaviour and digital advertising data into actionable insights for product strategy, marketing optimization and Q4 business planning.

![SQL](https://img.shields.io/badge/SQL-025E8C?style=for-the-badge)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![Chart.js](https://img.shields.io/badge/Chart.js-FF6384?style=for-the-badge&logo=chartdotjs&logoColor=white)

---

## 📌 Project Overview

Breaking Games is a board game publishing company. This externship project focuses on analysing its e-commerce and digital marketing data to identify revenue opportunities, improve marketing efficiency and investigate customer checkout abandonment.

The project integrates six source datasets into a structured SQLite database, applies SQL-based analytical techniques and delivers an executive dashboard supported by strategic business recommendations.

**Final Deliverable:** The Holiday Game Plan — a data-driven Q4 business strategy.

---

## 🎯 Business Objectives

- Identify top-performing products and revenue concentration.
- Develop a structured relational database for business analysis.
- Evaluate marketing channel and advertising campaign performance.
- Investigate cart abandonment and automated checkout activity.
- Identify opportunities to improve customer conversion.
- Develop an executive dashboard for strategic decision-making.
- Recommend inventory and marketing priorities for Q4.

---

## 📂 Dataset Overview

| Dataset | Analytical Purpose |
|---|---|
| Shopify Sales | Product revenue, sales volume and performance |
| Shopify Orders | Transaction-level sales analysis |
| Shopify Checkouts | Checkout behaviour and cart abandonment |
| Referrals | Website traffic and customer acquisition |
| Meta Campaigns | Advertising expenditure and campaign performance |
| Meta Ad Sets | Granular advertising performance analysis |

The six datasets provide a combined view of product performance, marketing expenditure, website traffic and customer purchasing behaviour.

---

## ⚙️ End-to-End Analytical Workflow

```mermaid
flowchart TD
    A[Six Source Datasets] --> B[SQLite Database]
    B --> C[Data Exploration and Profiling]
    C --> D[Data Cleaning and Transformation]
    D --> E[Database Modeling]
    E --> F[SQL Business Analysis]
    F --> G[Product Performance]
    F --> H[Marketing Performance]
    F --> I[Checkout Analysis]
    G --> J[KPI Development]
    H --> J
    I --> J
    J --> K[Executive Dashboard]
    K --> L[Q4 Business Recommendations]
```

---

## 🗄️ Database Architecture

The database is organized into three analytical layers.

### Source Layer

- shopify_sales
- shopify_orders
- shopify_checkouts
- referrals
- meta_campaigns
- meta_ad_sets

### Analytical Layer

- dim_product
- dim_referrer
- fact_product_performance

### Reporting Layer

- dashboard_metrics
- dashboard_leaderboard

The analytical model supports product-level performance analysis, traffic classification and consolidated business reporting.

---

## 🔍 Project Implementation

### 01. Data Exploration

- Imported and explored six source datasets.
- Examined table structures and data quality.
- Identified product rankings and initial business performance indicators.

[View SQL Script](sql/01_data_exploration.sql)

### 02. Database Architecture & Modeling

- Developed product and referral dimension tables.
- Standardized product identifiers and traffic classifications.
- Established logical relationships across analytical datasets.

[View SQL Script](sql/02_database_modeling.sql)

### 03. Product Performance Analysis

- Analysed product-level revenue and sales volume.
- Identified leading and underperforming products.
- Evaluated revenue concentration.
- Developed inventory and reorder recommendations.

[View SQL Script](sql/03_product_performance.sql)

### 04. Marketing & Channel Analysis

- Classified traffic into acquisition channels.
- Analysed Meta advertising expenditure.
- Evaluated campaign and channel efficiency.
- Developed Q4 marketing budget recommendations.

[View SQL Script](sql/04_marketing_analysis.sql)

### 05. Checkout & Abandonment Analysis

- Investigated customer checkout behaviour.
- Identified potential automated and bulk cart activity.
- Examined shipping costs and checkout drop-offs.
- Calculated an adjusted cart abandonment metric.

[View SQL Script](sql/05_checkout_analysis.sql)

### 06. Executive Dashboard Development

- Consolidated business performance indicators.
- Developed dashboard-ready reporting tables.
- Built an interactive HTML dashboard using Chart.js.
- Translated analytical findings into strategic recommendations.

[View SQL Script](sql/06_dashboard_metrics.sql)

---

## 📊 Key Performance Indicators

| KPI | Business Significance |
|---|---|
| Total Revenue | Overall sales performance |
| Meta Advertising Spend | Paid marketing investment |
| Meta Cost per Checkout | Advertising cost efficiency |
| Adjusted Cart Abandonment Rate | Checkout funnel performance |
| Top Product Revenue Share | Product revenue concentration |

---

## 💡 Key Business Insights

### Product Performance

Revenue concentration among leading products highlights opportunities to prioritize high-performing inventory and review low-performing catalog items.

### Marketing Efficiency

Comparing advertising expenditure with checkout activity provides insights into marketing efficiency and potential budget reallocation opportunities.

### Checkout Behaviour

Investigating automated cart activity helps distinguish genuine customer abandonment from potentially distorted checkout metrics.

### Shipping Costs

Shipping expenses were identified as a potential contributor to checkout drop-offs, supporting further investigation into shipping incentives.

---

## 📈 Executive Dashboard

The Holiday Game Plan dashboard consolidates business performance into an executive-level reporting interface.

### Dashboard Features

- Five executive KPI cards
- Top 10 products by revenue
- Product revenue distribution
- Traffic acquisition analysis
- Key business findings
- Strategic Q4 recommendations

### Dashboard Preview

![Dashboard Overview](assets/dashboard_preview.png1.png)

![Dashboard Analysis](assets/dashboard_preview.png2.png)

[View Dashboard Source](docs/index.html)

---

## 🚀 Strategic Recommendations

| Business Area | Recommended Action |
|---|---|
| Inventory Planning | Prioritize high-performing products for Q4 |
| Product Strategy | Review low-revenue catalog items |
| Paid Marketing | Evaluate inefficient campaigns and ad sets |
| Customer Acquisition | Explore higher-performing acquisition channels |
| Checkout Optimization | Investigate shipping incentives and product bundles |
| Business Reporting | Monitor key performance indicators regularly |

---

## 🛠️ Tools & Technologies

| Technology | Application |
|---|---|
| SQL | Data exploration, transformation and analysis |
| SQLite | Relational database management |
| DB Browser for SQLite | Database development and query execution |
| HTML5 | Dashboard structure |
| CSS & Tailwind CSS | Dashboard styling |
| JavaScript | Dashboard functionality |
| Chart.js | Interactive data visualization |
| Git & GitHub | Version control and project documentation |

---

## 📁 Repository Structure

```
Breaking-Games-SQL-Analytics/
│
├── assets/       # Dashboard screenshots and visual assets
├── data/         # Source data directory
├── database/     # Database architecture and schema
├── docs/         # Interactive HTML dashboard
├── reports/      # Holiday Game Plan report
├── sql/          # SQL analysis scripts
├── .gitignore
└── README.md
```

---

## 🧠 Skills Demonstrated

- SQL & Relational Database Design
- Data Cleaning & Transformation
- Data Modeling
- Exploratory Data Analysis
- E-Commerce Analytics
- Marketing Performance Analysis
- Customer Behaviour Analysis
- KPI Development
- Dashboard Development
- Business Intelligence
- Data Storytelling
- Strategic Business Recommendations

---

## 🔐 Data Confidentiality

This project was developed as part of an externship using company-provided datasets. Any publicly shared data and deliverables should comply with applicable confidentiality and data-sharing requirements.

---

## 👩‍💻 Author

### Neha Shinge

Data Analytics | Business Analytics | Business Intelligence

SQL & Database Architecture Externship — Breaking Games, Extern

[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github)](https://github.com/Neha664)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin)](https://linkedin.com/in/neha-shinge-957b7128b/)
[![Portfolio](https://img.shields.io/badge/Portfolio-4285F4?style=for-the-badge&logo=googlechrome&logoColor=white)](https://neha664.github.io)

---

*Transforming raw data into actionable business decisions.*

