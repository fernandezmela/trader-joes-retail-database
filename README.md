# Trader Joe's Retail Database System

A relational database project modeling Trader Joe's retail operations across physical stores and an online store. The system supports product categorization, store-level inventory tracking, sales transactions, customer purchase history, vendor-brand relationships, purchase orders, shipment tracking, and restocking logic.

## Project Overview

This project was built for a Database Systems course to simulate a realistic retail enterprise database. The database models daily operations such as checkout transactions, inventory updates, online ordering, and reorder workflows, while also supporting analytical queries for store performance and product sales insights.

The design includes:

- A normalized relational schema for a multi-store grocery retailer
- Physical store and web store specialization
- Product, brand, vendor, and category relationships
- Hierarchical product categories
- Store-specific inventory and pricing
- Registered and anonymous customer transactions
- Market basket line items with historical pricing
- Purchase order and shipment tables for restocking
- Command-line interfaces for customer, kiosk, cashier, manager, and vendor workflows

## Features

### Database Design

- Conceptual ER model for a retail enterprise
- Relational schema implemented in MySQL
- Primary keys, foreign keys, composite keys, and indexes
- Many-to-many relationships for product categories and vendor-brand mappings
- Store specialization using `physical_store` and `web_store` subtype tables

### Retail Operations

- Customer online shopping cart and checkout flow
- In-store self-checkout kiosk simulation
- Cashier point-of-sale workflow
- Inventory validation to prevent overselling
- Transaction logging with tax, delivery fees, service fees, and gratuity
- Product locator by aisle for physical stores

### Inventory and Restocking

- Store-level product inventory
- Reorder thresholds and target stock levels
- Suggested reorder quantity queries
- Purchase order and shipment tracking
- Vendor-facing fulfillment workflow

### Analytics Queries

The SQL file includes business queries such as:

- Top-selling products by physical store
- Top-selling products by state
- Stores with the highest sales this year
- Stores where Coke outsells Pepsi
- Product categories commonly purchased with milk
- Products below reorder threshold
- Sales by brand
- Sales by category
- Registered customer purchase history
- Anonymous customer transactions

## Repository Structure

```text
trader-joes-retail-database/
├── README.md
├── .env.example
├── .gitignore
├── schema/
│   └── trader_joes_schema_and_queries.sql
├── app/
│   └── app.sh
├── docs/
│   └── er_diagram.png
└── reports/
    └── database_systems_writeup.pdf
```

## Technologies Used

- MySQL
- SQL
- Bash
- Relational database design
- ER modeling

## Setup Instructions

### 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/trader-joes-retail-database.git
cd trader-joes-retail-database
```

### 2. Create your environment file

```bash
cp .env.example .env
```

Update `.env` with your local MySQL credentials:

```bash
DB_USER="your_mysql_username"
DB_PASS="your_mysql_password"
DB_NAME="trader_joe"
```

### 3. Load the database

```bash
mysql -u your_mysql_username -p < schema/trader_joes_schema_and_queries.sql
```

This creates the `trader_joe` database, creates the tables, inserts sample data, and includes analytical queries.

### 4. Run the command-line application

```bash
chmod +x app/app.sh
cd app
./app.sh
```

> Note: The app expects a local `.env` file with database credentials. If running from the `app/` directory, either copy `.env` there or adjust the script path to load the root `.env` file.

## Key Design Decisions

### Physical Stores vs. Web Store

The system uses a base `store` table with separate subtype tables for `physical_store` and `web_store`. This avoids unnecessary null values because physical stores require addresses and operating hours, while the web store requires a website URL and support email.

### Historical Price Integrity

Product prices are stored in `inventory` as the current store-specific price, but each transaction line item stores `unit_price_sold`. This preserves the exact price paid at the time of purchase, even if product prices change later.

### Anonymous Customers

Physical store transactions can occur without a registered customer. Instead of creating an artificial “guest customer,” the system allows `customer_id` to be `NULL` in `sale_transaction`, preserving realistic purchase behavior.

### Restocking Logic

The inventory table includes `reorder_threshold` and `target_stock_level`. When stock falls below the threshold, the system can identify products that need restocking and calculate suggested reorder quantities.

## Resume Description

Designed and implemented a MySQL relational database system modeling Trader Joe's retail operations, including inventory tracking, customer transactions, vendor relationships, purchase orders, and restocking logic. Built SQL analytics queries and Bash-based command-line interfaces for checkout, online ordering, inventory management, and vendor fulfillment workflows.
