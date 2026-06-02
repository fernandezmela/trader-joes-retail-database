-- Trader Joe's Retail Database Queries

DROP DATABASE IF EXISTS trader_joe;
CREATE DATABASE trader_joe;
USE trader_joe;

-- TABLE CREATION: Corresponds with ER diagram and tables made

CREATE TABLE brand (
    brand_id INT AUTO_INCREMENT,
    brand_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (brand_id)
);

CREATE TABLE vendor (
    vendor_id INT AUTO_INCREMENT,
    vendor_name VARCHAR(255) NOT NULL,
    PRIMARY KEY (vendor_id)
);

CREATE TABLE shipment (
    shipment_id INT AUTO_INCREMENT,
    delivery_date DATE NOT NULL,
    PRIMARY KEY (shipment_id)
);

-- Store supertype. Details live in physical_store or web_store.
CREATE TABLE store (
    store_id INT AUTO_INCREMENT, #Unique sequential number (easy for Primary Keys)
    PRIMARY KEY (store_id)
);

CREATE TABLE physical_store (
    store_id INT NOT NULL,
    street VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state CHAR(2) NOT NULL,
    zip VARCHAR(20) NOT NULL,
    operating_hours VARCHAR(100),
    PRIMARY KEY (store_id),
    FOREIGN KEY (store_id) REFERENCES store(store_id)
);

CREATE TABLE web_store (
    store_id INT NOT NULL,
    website_url VARCHAR(255) NOT NULL,
    support_email VARCHAR(255) NOT NULL,
    PRIMARY KEY (store_id),
    FOREIGN KEY (store_id) REFERENCES store(store_id)
);

CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    street VARCHAR(255),
    city VARCHAR(100),
    state CHAR(2),
    zip VARCHAR(20),
    PRIMARY KEY (customer_id)
);

CREATE TABLE category (
    category_id INT AUTO_INCREMENT,
    category_name VARCHAR(255) NOT NULL,
    parent_category_id INT,
    PRIMARY KEY (category_id),
    FOREIGN KEY (parent_category_id) REFERENCES category(category_id)
);

CREATE TABLE product (
    upc VARCHAR(15) NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    size DECIMAL(10,2),
    unit_of_measure VARCHAR(50),
    brand_id INT NOT NULL,
    PRIMARY KEY (upc),
    FOREIGN KEY (brand_id) REFERENCES brand(brand_id)
);

CREATE TABLE edible_product (
    upc VARCHAR(15) NOT NULL,
    serving_size VARCHAR(100),
    calories_per_serving INT,
    dietary_certifications VARCHAR(255),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

CREATE TABLE non_edible_product (
    upc VARCHAR(15) NOT NULL,
    hazmat_warning_required BOOLEAN DEFAULT FALSE,
    requires_assembly BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

CREATE TABLE produce (
    upc VARCHAR(15) NOT NULL,
    produce_type VARCHAR(50),
    variety VARCHAR(100),
    is_organic BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE dairy (
    upc VARCHAR(15) NOT NULL,
    fat_percentage DECIMAL(5,2),
    pasteurization_type VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE frozen_food (
    upc VARCHAR(15) NOT NULL,
    defrost_instructions VARCHAR(255),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE meat_seafood (
    upc VARCHAR(15) NOT NULL,
    animal_species VARCHAR(100),
    cut_name VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE beverage (
    upc VARCHAR(15) NOT NULL,
    packaging_type VARCHAR(50),
    is_carbonated BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE snack (
    upc VARCHAR(15) NOT NULL,
    snack_type VARCHAR(100),
    primary_flavor VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE premade_meal (
    upc VARCHAR(15) NOT NULL,
    cuisine_type VARCHAR(100),
    prep_method VARCHAR(255),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE pantry_goods (
    upc VARCHAR(15) NOT NULL,
    regional_origin VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES edible_product(upc)
);

CREATE TABLE personal_care (
    upc VARCHAR(15) NOT NULL,
    target_skin_type VARCHAR(100),
    scent VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES non_edible_product(upc)
);

CREATE TABLE floral (
    upc VARCHAR(15) NOT NULL,
    bloom_stage VARCHAR(100),
    toxicity_to_pets VARCHAR(255),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES non_edible_product(upc)
);

CREATE TABLE cleaning_supply (
    upc VARCHAR(15) NOT NULL,
    chemical_base VARCHAR(100),
    surface_type VARCHAR(100),
    PRIMARY KEY (upc),
    FOREIGN KEY (upc) REFERENCES non_edible_product(upc)
);

CREATE TABLE aisle (
    aisle_id INT AUTO_INCREMENT,
    store_id INT NOT NULL,
    aisle_identifier VARCHAR(50) NOT NULL,
    PRIMARY KEY (aisle_id),
    FOREIGN KEY (store_id) REFERENCES physical_store(store_id)
);

CREATE TABLE product_placement_map (
    aisle_id INT NOT NULL,
    upc VARCHAR(15) NOT NULL,
    PRIMARY KEY (aisle_id, upc),
    FOREIGN KEY (aisle_id) REFERENCES aisle(aisle_id),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

CREATE TABLE product_category_map (
    upc VARCHAR(15) NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (upc, category_id),
    FOREIGN KEY (upc) REFERENCES product(upc),
    FOREIGN KEY (category_id) REFERENCES category(category_id)
);

CREATE TABLE vendor_brand_map (
    vendor_id INT NOT NULL,
    brand_id INT NOT NULL,
    PRIMARY KEY (vendor_id, brand_id),
    FOREIGN KEY (vendor_id) REFERENCES vendor(vendor_id),
    FOREIGN KEY (brand_id) REFERENCES brand(brand_id)
);

CREATE TABLE inventory (
    store_id INT NOT NULL,
    upc VARCHAR(15) NOT NULL,
    quantity_on_hand INT NOT NULL DEFAULT 0,
    current_price DECIMAL(10,2) NOT NULL,
    reorder_threshold INT NOT NULL DEFAULT 10,
    target_stock_level INT NOT NULL DEFAULT 50,
    PRIMARY KEY (store_id, upc),
    FOREIGN KEY (store_id) REFERENCES store(store_id),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

-- Renamed from transaction to sale_transaction because TRANSACTION can conflict with SQL keywords.
-- customer_id is optional so anonymous walk-in purchases can be stored with NULL.
CREATE TABLE sale_transaction (
    transaction_id INT AUTO_INCREMENT,
    store_id INT NOT NULL,
    customer_id INT NULL,
    transaction_date DATE NOT NULL,
    transaction_time TIME NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    delivery_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    service_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    gratuity DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (transaction_id),
    FOREIGN KEY (store_id) REFERENCES store(store_id),
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
);

CREATE TABLE line_item (
    transaction_id INT NOT NULL,
    upc VARCHAR(15) NOT NULL,
    quantity_purchased INT NOT NULL,
    unit_price_sold DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (transaction_id, upc),
    FOREIGN KEY (transaction_id) REFERENCES sale_transaction(transaction_id),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

CREATE TABLE purchase_order (
    po_number INT AUTO_INCREMENT,
    store_id INT NOT NULL,
    vendor_id INT NOT NULL,
    shipment_id INT,
    order_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL,
    PRIMARY KEY (po_number),
    FOREIGN KEY (store_id) REFERENCES store(store_id),
    FOREIGN KEY (vendor_id) REFERENCES vendor(vendor_id),
    FOREIGN KEY (shipment_id) REFERENCES shipment(shipment_id)
);

CREATE TABLE po_line_item (
    po_number INT NOT NULL,
    upc VARCHAR(15) NOT NULL,
    quantity_ordered INT NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (po_number, upc),
    FOREIGN KEY (po_number) REFERENCES purchase_order(po_number),
    FOREIGN KEY (upc) REFERENCES product(upc)
);

-- Helpful indexes
CREATE INDEX idx_sale_transaction_store ON sale_transaction(store_id);
CREATE INDEX idx_sale_transaction_customer ON sale_transaction(customer_id);
CREATE INDEX idx_sale_transaction_date ON sale_transaction(transaction_date);
CREATE INDEX idx_line_item_upc ON line_item(upc);
CREATE INDEX idx_inventory_upc ON inventory(upc);
CREATE INDEX idx_physical_store_state ON physical_store(state);

-- =========================
-- SAMPLE DATA
-- =========================

INSERT INTO brand (brand_id, brand_name) VALUES
(1, 'Trader Joe''s Store Brand'),
(2, 'Coke'),
(3, 'Pepsi'),
(4, 'DairyPure'),
(5, 'Clorox'),
(6, 'Windex'),
(7, 'Chobani'),
(8, 'Tropicana'),
(9, 'Kind'),
(10, 'Dole');

INSERT INTO vendor (vendor_id, vendor_name) VALUES
(100, 'National Fresh Produce Co.'),
(101, 'Global Household Supplies'),
(102, 'Beverage Distribution Inc.'),
(103, 'Dairy and Cold Chain Supply'),
(104, 'Frozen Foods Wholesale'),
(105, 'Snack Partners LLC');

INSERT INTO store (store_id) VALUES (1), (2), (3), (4);

INSERT INTO physical_store (store_id, street, city, state, zip, operating_hours) VALUES
(1, '405 E 59th Street', 'New York', 'NY', '10022', '8:00AM-9:00PM Daily'),
(2, '270 Mohegan Ave', 'New London', 'CT', '06320', '8:00AM-9:00PM Daily'),
(3, '1317 Beacon Street', 'Boston', 'MA', '02446', '8:00AM-9:00PM Daily');

INSERT INTO web_store (store_id, website_url, support_email) VALUES
(4, 'https://www.traderjoes.com', 'support@traderjoes.com');

INSERT INTO customer (customer_id, first_name, last_name, email, street, city, state, zip) VALUES
(5001, 'Muhammad', 'Abdullah', 'm.abdullah@email.com', '270 Mohegan Ave', 'New London', 'CT', '06320'),
(5002, 'Sammy', 'Smith', 'sammy.s@email.com', '405 E 59th St', 'New York', 'NY', '10022'),
(5003, 'Melanie', 'Fernandez', 'melanie.f@email.com', '123 Williams St', 'New London', 'CT', '06320'),
(5004, 'Jordan', 'Lee', 'jordan.lee@email.com', '77 Beacon St', 'Boston', 'MA', '02108'),
(5005, 'Avery', 'Patel', 'avery.patel@email.com', '14 Main St', 'Providence', 'RI', '02903');

INSERT INTO category (category_id, category_name, parent_category_id) VALUES
(10, 'Food', NULL),
(11, 'Produce', 10),
(12, 'Beverage', 10),
(13, 'Dairy', 10),
(14, 'Frozen Food', 10),
(15, 'Snack', 10),
(16, 'Premade Meal', 10),
(17, 'Pantry Goods', 10),
(20, 'Non-Food', NULL),
(21, 'Cleaning Supplies', 20),
(22, 'Personal Care', 20),
(23, 'Floral', 20);

INSERT INTO product (upc, product_name, size, unit_of_measure, brand_id) VALUES
('000000000000001', 'Whole Milk', 1.00, 'gallon', 4),
('000000000000002', 'Organic Bananas', 2.00, 'lb', 1),
('000000000000003', 'Honeycrisp Apples', 3.00, 'lb', 10),
('000000000000004', 'Coke Bottle', 2.00, 'liter', 2),
('000000000000005', 'Pepsi Bottle', 2.00, 'liter', 3),
('000000000000006', 'Greek Yogurt', 5.30, 'oz', 7),
('000000000000007', 'Orange Juice', 52.00, 'fl oz', 8),
('000000000000008', 'Frozen Mandarin Chicken', 22.00, 'oz', 1),
('000000000000009', 'Dark Chocolate Peanut Butter Cups', 16.00, 'oz', 1),
('000000000000010', 'Granola Bars', 6.00, 'bars', 9),
('000000000000011', 'Pasta Sauce', 24.00, 'oz', 1),
('000000000000012', 'Chicken Wrap', 1.00, 'each', 1),
('000000000000013', 'Glass Cleaner', 23.00, 'fl oz', 6),
('000000000000014', 'Disinfecting Wipes', 75.00, 'count', 5),
('000000000000015', 'Hand Soap', 12.00, 'fl oz', 1),
('000000000000016', 'Tulip Bouquet', 1.00, 'bunch', 1);

INSERT INTO edible_product (upc, serving_size, calories_per_serving, dietary_certifications) VALUES
('000000000000001', '1 cup', 150, 'None'),
('000000000000002', '1 banana', 105, 'Organic'),
('000000000000003', '1 apple', 95, 'None'),
('000000000000004', '12 fl oz', 140, 'None'),
('000000000000005', '12 fl oz', 150, 'None'),
('000000000000006', '1 container', 120, 'Kosher'),
('000000000000007', '8 fl oz', 110, 'None'),
('000000000000008', '1 cup', 320, 'None'),
('000000000000009', '2 pieces', 190, 'None'),
('000000000000010', '1 bar', 180, 'Gluten Free'),
('000000000000011', '1/2 cup', 80, 'Vegan'),
('000000000000012', '1 wrap', 420, 'None');

INSERT INTO non_edible_product (upc, hazmat_warning_required, requires_assembly) VALUES
('000000000000013', TRUE, FALSE),
('000000000000014', TRUE, FALSE),
('000000000000015', FALSE, FALSE),
('000000000000016', FALSE, FALSE);

INSERT INTO produce (upc, produce_type, variety, is_organic) VALUES
('000000000000002', 'Fruit', 'Banana', TRUE),
('000000000000003', 'Fruit', 'Honeycrisp', FALSE);

INSERT INTO dairy (upc, fat_percentage, pasteurization_type) VALUES
('000000000000001', 3.25, 'Pasteurized'),
('000000000000006', 2.00, 'Pasteurized');

INSERT INTO beverage (upc, packaging_type, is_carbonated) VALUES
('000000000000004', 'Bottle', TRUE),
('000000000000005', 'Bottle', TRUE),
('000000000000007', 'Carton', FALSE);

INSERT INTO frozen_food (upc, defrost_instructions) VALUES
('000000000000008', 'Cook from frozen in oven or skillet');

INSERT INTO snack (upc, snack_type, primary_flavor) VALUES
('000000000000009', 'Candy', 'Chocolate Peanut Butter'),
('000000000000010', 'Bar', 'Almond');

INSERT INTO pantry_goods (upc, regional_origin) VALUES
('000000000000011', 'Italy');

INSERT INTO premade_meal (upc, cuisine_type, prep_method) VALUES
('000000000000012', 'American', 'Ready to eat');

INSERT INTO cleaning_supply (upc, chemical_base, surface_type) VALUES
('000000000000013', 'Ammonia', 'Glass and Window'),
('000000000000014', 'Bleach-free disinfectant', 'Multi-surface');

INSERT INTO personal_care (upc, target_skin_type, scent) VALUES
('000000000000015', 'All skin types', 'Lavender');

INSERT INTO floral (upc, bloom_stage, toxicity_to_pets) VALUES
('000000000000016', 'Fresh cut', 'Toxic to cats');

INSERT INTO product_category_map (upc, category_id) VALUES
('000000000000001', 13),
('000000000000002', 11),
('000000000000003', 11),
('000000000000004', 12),
('000000000000005', 12),
('000000000000006', 13),
('000000000000007', 12),
('000000000000008', 14),
('000000000000009', 15),
('000000000000010', 15),
('000000000000011', 17),
('000000000000012', 16),
('000000000000013', 21),
('000000000000014', 21),
('000000000000015', 22),
('000000000000016', 23);

INSERT INTO vendor_brand_map (vendor_id, brand_id) VALUES
(100, 1),
(100, 10),
(101, 5),
(101, 6),
(102, 2),
(102, 3),
(102, 8),
(103, 4),
(103, 7),
(104, 1),
(105, 1),
(105, 9);

INSERT INTO aisle (aisle_id, store_id, aisle_identifier) VALUES
(1, 1, 'Produce - Front'),
(2, 1, 'Dairy and Beverages'),
(3, 1, 'Frozen Food'),
(4, 1, 'Snacks and Pantry'),
(5, 1, 'Cleaning and Household'),
(6, 2, 'Produce - Front'),
(7, 2, 'Dairy and Beverages'),
(8, 2, 'Frozen Food'),
(9, 2, 'Snacks and Pantry'),
(10, 2, 'Cleaning and Household'),
(11, 3, 'Produce - Front'),
(12, 3, 'Dairy and Beverages'),
(13, 3, 'Frozen Food'),
(14, 3, 'Snacks and Pantry'),
(15, 3, 'Cleaning and Household');

INSERT INTO product_placement_map (aisle_id, upc) VALUES
(1, '000000000000002'), (1, '000000000000003'),
(2, '000000000000001'), (2, '000000000000004'), (2, '000000000000005'), (2, '000000000000006'), (2, '000000000000007'),
(3, '000000000000008'),
(4, '000000000000009'), (4, '000000000000010'), (4, '000000000000011'), (4, '000000000000012'),
(5, '000000000000013'), (5, '000000000000014'), (5, '000000000000015'), (5, '000000000000016'),
(6, '000000000000002'), (6, '000000000000003'),
(7, '000000000000001'), (7, '000000000000004'), (7, '000000000000005'), (7, '000000000000006'), (7, '000000000000007'),
(8, '000000000000008'),
(9, '000000000000009'), (9, '000000000000010'), (9, '000000000000011'), (9, '000000000000012'),
(10, '000000000000013'), (10, '000000000000014'), (10, '000000000000015'), (10, '000000000000016'),
(11, '000000000000002'), (11, '000000000000003'),
(12, '000000000000001'), (12, '000000000000004'), (12, '000000000000005'), (12, '000000000000006'), (12, '000000000000007'),
(13, '000000000000008'),
(14, '000000000000009'), (14, '000000000000010'), (14, '000000000000011'), (14, '000000000000012'),
(15, '000000000000013'), (15, '000000000000014'), (15, '000000000000015'), (15, '000000000000016');

INSERT INTO inventory (store_id, upc, quantity_on_hand, current_price, reorder_threshold, target_stock_level) VALUES
(1, '000000000000001', 42, 4.29, 15, 80),
(1, '000000000000002', 120, 0.29, 30, 200),
(1, '000000000000003', 65, 1.29, 25, 120),
(1, '000000000000004', 80, 2.49, 20, 150),
(1, '000000000000005', 60, 2.39, 20, 150),
(1, '000000000000006', 48, 1.49, 15, 80),
(1, '000000000000007', 35, 3.99, 15, 70),
(1, '000000000000008', 20, 5.99, 10, 45),
(1, '000000000000009', 90, 4.49, 20, 130),
(1, '000000000000010', 12, 5.99, 15, 60),
(1, '000000000000011', 55, 2.99, 15, 80),
(1, '000000000000012', 8, 4.99, 10, 35),
(1, '000000000000013', 18, 4.35, 10, 40),
(1, '000000000000014', 9, 5.49, 10, 40),
(1, '000000000000015', 22, 3.99, 10, 50),
(1, '000000000000016', 14, 6.99, 8, 30),

(2, '000000000000001', 55, 4.19, 15, 80),
(2, '000000000000002', 140, 0.29, 30, 200),
(2, '000000000000003', 70, 1.19, 25, 120),
(2, '000000000000004', 45, 2.49, 20, 150),
(2, '000000000000005', 95, 2.39, 20, 150),
(2, '000000000000006', 30, 1.49, 15, 80),
(2, '000000000000007', 40, 3.89, 15, 70),
(2, '000000000000008', 25, 5.99, 10, 45),
(2, '000000000000009', 100, 4.49, 20, 130),
(2, '000000000000010', 50, 5.99, 15, 60),
(2, '000000000000011', 49, 2.99, 15, 80),
(2, '000000000000012', 16, 4.99, 10, 35),
(2, '000000000000013', 11, 4.35, 10, 40),
(2, '000000000000014', 15, 5.49, 10, 40),
(2, '000000000000015', 23, 3.99, 10, 50),
(2, '000000000000016', 10, 6.99, 8, 30),

(3, '000000000000001', 35, 4.39, 15, 80),
(3, '000000000000002', 110, 0.29, 30, 200),
(3, '000000000000003', 85, 1.39, 25, 120),
(3, '000000000000004', 75, 2.59, 20, 150),
(3, '000000000000005', 50, 2.49, 20, 150),
(3, '000000000000006', 20, 1.59, 15, 80),
(3, '000000000000007', 12, 3.99, 15, 70),
(3, '000000000000008', 18, 6.19, 10, 45),
(3, '000000000000009', 88, 4.59, 20, 130),
(3, '000000000000010', 42, 6.09, 15, 60),
(3, '000000000000011', 60, 3.09, 15, 80),
(3, '000000000000012', 11, 5.09, 10, 35),
(3, '000000000000013', 20, 4.45, 10, 40),
(3, '000000000000014', 7, 5.59, 10, 40),
(3, '000000000000015', 30, 4.09, 10, 50),
(3, '000000000000016', 13, 7.09, 8, 30),

(4, '000000000000001', 500, 4.09, 100, 800),
(4, '000000000000004', 650, 2.29, 100, 900),
(4, '000000000000005', 620, 2.29, 100, 900),
(4, '000000000000008', 300, 5.79, 75, 500),
(4, '000000000000009', 420, 4.29, 75, 600),
(4, '000000000000010', 350, 5.79, 75, 500),
(4, '000000000000011', 410, 2.79, 75, 500),
(4, '000000000000013', 260, 4.15, 60, 350),
(4, '000000000000014', 300, 5.29, 60, 350),
(4, '000000000000015', 250, 3.79, 60, 350);

-- Transactions include registered customers and anonymous walk-in customers with customer_id = NULL.
INSERT INTO sale_transaction (transaction_id, store_id, customer_id, transaction_date, transaction_time, total_amount, payment_method, tax_amount, delivery_fee, service_fee, gratuity) VALUES
(1001, 1, NULL, '2026-01-10', '09:15:00', 15.36, 'Cash', 0.89, 0.00, 0.00, 0.00),
(1002, 1, 5002, '2026-01-11', '13:20:00', 25.42, 'Visa Debit', 1.47, 0.00, 0.00, 0.00),
(1003, 1, 5003, '2026-02-03', '17:45:00', 31.95, 'Credit Card', 1.85, 0.00, 0.00, 0.00),
(1004, 1, NULL, '2026-02-19', '11:30:00', 18.72, 'Cash', 1.08, 0.00, 0.00, 0.00),
(1005, 1, 5001, '2026-03-07', '15:10:00', 38.26, 'Visa', 2.21, 0.00, 0.00, 0.00),
(1006, 1, NULL, '2026-03-21', '10:05:00', 13.82, 'Cash', 0.80, 0.00, 0.00, 0.00),
(1007, 1, 5004, '2026-04-02', '19:10:00', 45.12, 'Credit Card', 2.61, 0.00, 0.00, 0.00),
(1008, 1, NULL, '2026-04-08', '12:00:00', 21.71, 'Cash', 1.25, 0.00, 0.00, 0.00),

(2001, 2, 5001, '2026-01-12', '10:25:00', 22.30, 'Visa', 1.29, 0.00, 0.00, 0.00),
(2002, 2, NULL, '2026-01-18', '14:50:00', 17.06, 'Cash', 0.99, 0.00, 0.00, 0.00),
(2003, 2, 5003, '2026-02-09', '16:15:00', 28.88, 'Credit Card', 1.67, 0.00, 0.00, 0.00),
(2004, 2, NULL, '2026-02-25', '18:30:00', 19.39, 'Cash', 1.12, 0.00, 0.00, 0.00),
(2005, 2, 5005, '2026-03-10', '09:45:00', 42.51, 'Visa Debit', 2.46, 0.00, 0.00, 0.00),
(2006, 2, NULL, '2026-03-27', '13:05:00', 16.24, 'Cash', 0.94, 0.00, 0.00, 0.00),
(2007, 2, 5002, '2026-04-04', '17:20:00', 36.88, 'Credit Card', 2.13, 0.00, 0.00, 0.00),
(2008, 2, NULL, '2026-04-12', '11:35:00', 24.03, 'Cash', 1.39, 0.00, 0.00, 0.00),

(3001, 3, 5004, '2026-01-08', '08:55:00', 27.34, 'Visa', 1.58, 0.00, 0.00, 0.00),
(3002, 3, NULL, '2026-01-22', '12:40:00', 14.95, 'Cash', 0.86, 0.00, 0.00, 0.00),
(3003, 3, 5005, '2026-02-11', '18:05:00', 39.99, 'Credit Card', 2.31, 0.00, 0.00, 0.00),
(3004, 3, NULL, '2026-02-28', '15:30:00', 22.47, 'Cash', 1.30, 0.00, 0.00, 0.00),
(3005, 3, 5003, '2026-03-09', '11:20:00', 44.18, 'Visa Debit', 2.55, 0.00, 0.00, 0.00),
(3006, 3, NULL, '2026-03-30', '19:45:00', 17.92, 'Cash', 1.04, 0.00, 0.00, 0.00),
(3007, 3, 5002, '2026-04-05', '13:15:00', 34.75, 'Credit Card', 2.01, 0.00, 0.00, 0.00),
(3008, 3, NULL, '2026-04-15', '10:10:00', 20.61, 'Cash', 1.19, 0.00, 0.00, 0.00),

(4001, 4, 5001, '2026-02-10', '09:15:00', 65.30, 'Visa', 0.00, 3.99, 3.64, 5.64),
(4002, 4, 5003, '2026-03-22', '20:05:00', 58.40, 'Credit Card', 0.00, 3.99, 2.75, 4.50),
(4003, 4, 5005, '2026-04-11', '16:35:00', 73.25, 'Visa Debit', 0.00, 3.99, 3.50, 6.00);

INSERT INTO line_item (transaction_id, upc, quantity_purchased, unit_price_sold) VALUES
(1001, '000000000000001', 2, 4.29),
(1001, '000000000000004', 2, 2.49),
(1001, '000000000000010', 1, 5.99),
(1002, '000000000000001', 1, 4.29),
(1002, '000000000000003', 4, 1.29),
(1002, '000000000000009', 2, 4.49),
(1002, '000000000000013', 1, 4.35),
(1003, '000000000000004', 5, 2.49),
(1003, '000000000000005', 1, 2.39),
(1003, '000000000000008', 2, 5.99),
(1003, '000000000000012', 1, 4.99),
(1004, '000000000000001', 1, 4.29),
(1004, '000000000000002', 6, 0.29),
(1004, '000000000000006', 3, 1.49),
(1004, '000000000000009', 1, 4.49),
(1005, '000000000000004', 6, 2.49),
(1005, '000000000000011', 3, 2.99),
(1005, '000000000000014', 2, 5.49),
(1005, '000000000000016', 1, 6.99),
(1006, '000000000000001', 1, 4.29),
(1006, '000000000000010', 1, 5.99),
(1006, '000000000000015', 1, 3.99),
(1007, '000000000000004', 7, 2.49),
(1007, '000000000000005', 2, 2.39),
(1007, '000000000000008', 2, 5.99),
(1007, '000000000000009', 2, 4.49),
(1008, '000000000000001', 2, 4.29),
(1008, '000000000000003', 3, 1.29),
(1008, '000000000000012', 1, 4.99),
(1008, '000000000000013', 1, 4.35),

(2001, '000000000000001', 2, 4.19),
(2001, '000000000000005', 4, 2.39),
(2001, '000000000000006', 2, 1.49),
(2002, '000000000000001', 1, 4.19),
(2002, '000000000000004', 1, 2.49),
(2002, '000000000000005', 3, 2.39),
(2002, '000000000000010', 1, 5.99),
(2003, '000000000000005', 7, 2.39),
(2003, '000000000000009', 2, 4.49),
(2003, '000000000000011', 1, 2.99),
(2004, '000000000000001', 1, 4.19),
(2004, '000000000000002', 8, 0.29),
(2004, '000000000000007', 2, 3.89),
(2004, '000000000000013', 1, 4.35),
(2005, '000000000000005', 8, 2.39),
(2005, '000000000000008', 2, 5.99),
(2005, '000000000000014', 1, 5.49),
(2005, '000000000000016', 1, 6.99),
(2006, '000000000000001', 2, 4.19),
(2006, '000000000000006', 2, 1.49),
(2006, '000000000000010', 1, 5.99),
(2007, '000000000000004', 2, 2.49),
(2007, '000000000000005', 7, 2.39),
(2007, '000000000000009', 2, 4.49),
(2007, '000000000000012', 1, 4.99),
(2008, '000000000000001', 1, 4.19),
(2008, '000000000000003', 5, 1.19),
(2008, '000000000000011', 2, 2.99),
(2008, '000000000000015', 1, 3.99),

(3001, '000000000000001', 2, 4.39),
(3001, '000000000000004', 3, 2.59),
(3001, '000000000000007', 1, 3.99),
(3001, '000000000000010', 1, 6.09),
(3002, '000000000000001', 1, 4.39),
(3002, '000000000000005', 2, 2.49),
(3002, '000000000000006', 2, 1.59),
(3003, '000000000000004', 6, 2.59),
(3003, '000000000000008', 2, 6.19),
(3003, '000000000000009', 2, 4.59),
(3004, '000000000000001', 2, 4.39),
(3004, '000000000000002', 5, 0.29),
(3004, '000000000000011', 2, 3.09),
(3004, '000000000000013', 1, 4.45),
(3005, '000000000000004', 8, 2.59),
(3005, '000000000000005', 1, 2.49),
(3005, '000000000000014', 2, 5.59),
(3005, '000000000000016', 1, 7.09),
(3006, '000000000000001', 1, 4.39),
(3006, '000000000000003', 4, 1.39),
(3006, '000000000000010', 1, 6.09),
(3007, '000000000000004', 5, 2.59),
(3007, '000000000000008', 2, 6.19),
(3007, '000000000000012', 1, 5.09),
(3008, '000000000000001', 2, 4.39),
(3008, '000000000000006', 2, 1.59),
(3008, '000000000000015', 1, 4.09),

(4001, '000000000000001', 4, 4.09),
(4001, '000000000000004', 6, 2.29),
(4001, '000000000000008', 3, 5.79),
(4001, '000000000000010', 2, 5.79),
(4002, '000000000000005', 8, 2.29),
(4002, '000000000000009', 4, 4.29),
(4002, '000000000000011', 3, 2.79),
(4002, '000000000000013', 2, 4.15),
(4003, '000000000000001', 3, 4.09),
(4003, '000000000000004', 4, 2.29),
(4003, '000000000000005', 3, 2.29),
(4003, '000000000000014', 3, 5.29),
(4003, '000000000000015', 2, 3.79);

INSERT INTO shipment (shipment_id, delivery_date) VALUES
(8801, '2026-04-20'),
(8802, '2026-04-22'),
(8803, '2026-04-25');

INSERT INTO purchase_order (po_number, store_id, vendor_id, shipment_id, order_date, status) VALUES
(9001, 1, 100, 8801, '2026-04-15', 'Delivered'),
(9002, 1, 105, NULL, '2026-04-24', 'Pending'),
(9003, 2, 102, 8802, '2026-04-17', 'Delivered'),
(9004, 3, 101, 8803, '2026-04-18', 'Shipped'),
(9005, 4, 103, NULL, '2026-04-24', 'Pending');

INSERT INTO po_line_item (po_number, upc, quantity_ordered, unit_cost) VALUES
(9001, '000000000000002', 200, 0.12),
(9001, '000000000000003', 100, 0.60),
(9002, '000000000000010', 80, 2.50),
(9003, '000000000000004', 120, 1.05),
(9003, '000000000000005', 120, 1.00),
(9004, '000000000000014', 90, 2.20),
(9005, '000000000000001', 300, 2.10),
(9005, '000000000000006', 150, 0.75);

-- REQUIRED / USEFUL QUERIES
#Only to be ran after data has been created, or it will crash

-- Requirement 1: Top-selling products overall.
SELECT 
    p.upc,
    p.product_name,
    SUM(li.quantity_purchased) AS total_units_sold,
    SUM(li.quantity_purchased * li.unit_price_sold) AS total_revenue
FROM product p, line_item li
WHERE p.upc = li.upc
GROUP BY p.upc, p.product_name
ORDER BY total_units_sold DESC;

-- Requirement 2: Top 20 selling products at each store.
SELECT *
FROM (
    SELECT 
        st.store_id,
        p.upc,
        p.product_name,
        SUM(li.quantity_purchased) AS total_units_sold,
        ROW_NUMBER() OVER (
            PARTITION BY st.store_id
            ORDER BY SUM(li.quantity_purchased) DESC
        ) AS product_rank
    FROM sale_transaction st, line_item li, product p
    WHERE st.transaction_id = li.transaction_id
    AND li.upc = p.upc
    GROUP BY st.store_id, p.upc, p.product_name
) ranked_products
WHERE product_rank <= 20
ORDER BY store_id, product_rank;

-- Reuqirement 3: Top 20 selling products in each physical store state.
SELECT *
FROM (
    SELECT 
        ps.state,
        p.upc,
        p.product_name,
        SUM(li.quantity_purchased) AS total_units_sold,
        ROW_NUMBER() OVER (
            PARTITION BY ps.state
            ORDER BY SUM(li.quantity_purchased) DESC
        ) AS product_rank
    FROM physical_store ps, sale_transaction st, line_item li, product p
    WHERE ps.store_id = st.store_id
    AND st.transaction_id = li.transaction_id
    AND li.upc = p.upc
    GROUP BY ps.state, p.upc, p.product_name
) ranked_products
WHERE product_rank <= 20
ORDER BY state, product_rank;

-- Requirement 4: Five stores with the most sales so far this year.
SELECT 
    st.store_id,
    ps.city,
    ps.state,
    SUM(st.total_amount) AS total_sales
FROM sale_transaction st, physical_store ps
WHERE st.store_id = ps.store_id
AND YEAR(st.transaction_date) = YEAR(CURDATE())
GROUP BY st.store_id, ps.city, ps.state
ORDER BY total_sales DESC
LIMIT 5;

-- Requirement 5: Stores where Coke outsells Pepsi.
SELECT 
    st.store_id,
    ps.city,
    ps.state,
    SUM(CASE WHEN b.brand_name = 'Coke' THEN li.quantity_purchased ELSE 0 END) AS coke_sold,
    SUM(CASE WHEN b.brand_name = 'Pepsi' THEN li.quantity_purchased ELSE 0 END) AS pepsi_sold
FROM sale_transaction st, line_item li, product p, brand b, physical_store ps
WHERE st.transaction_id = li.transaction_id
AND li.upc = p.upc
AND p.brand_id = b.brand_id
AND st.store_id = ps.store_id
AND b.brand_name IN ('Coke', 'Pepsi')
GROUP BY st.store_id, ps.city, ps.state
HAVING coke_sold > pepsi_sold;

-- Requirement 6: Count stores where Coke outsells Pepsi.
SELECT COUNT(*) AS number_of_stores_where_coke_outsells_pepsi
FROM (
    SELECT 
        st.store_id,
        SUM(CASE WHEN b.brand_name = 'Coke' THEN li.quantity_purchased ELSE 0 END) AS coke_sold,
        SUM(CASE WHEN b.brand_name = 'Pepsi' THEN li.quantity_purchased ELSE 0 END) AS pepsi_sold
    FROM sale_transaction st, line_item li, product p, brand b, physical_store ps
    WHERE st.transaction_id = li.transaction_id
    AND li.upc = p.upc
    AND p.brand_id = b.brand_id
    AND st.store_id = ps.store_id
    AND b.brand_name IN ('Coke', 'Pepsi')
    GROUP BY st.store_id
    HAVING coke_sold > pepsi_sold
) coke_winning_stores;

-- Requirement 7: Top 3 categories customers buy in addition to milk.
SELECT 
    c.category_name,
    SUM(li2.quantity_purchased) AS quantity_bought_with_milk
FROM line_item li1, product p1, line_item li2, product p2, product_category_map pcm, category c
WHERE li1.upc = p1.upc
AND li1.transaction_id = li2.transaction_id
AND li2.upc = p2.upc
AND p2.upc = pcm.upc
AND pcm.category_id = c.category_id
AND p1.product_name LIKE '%Milk%'
AND p2.product_name NOT LIKE '%Milk%'
GROUP BY c.category_id, c.category_name
ORDER BY quantity_bought_with_milk DESC
LIMIT 3;

-- Requirement 8: Products below reorder threshold.
SELECT 
    i.store_id,
    p.upc,
    p.product_name,
    i.quantity_on_hand,
    i.reorder_threshold,
    i.target_stock_level
FROM inventory i, product p
WHERE i.upc = p.upc
AND i.quantity_on_hand <= i.reorder_threshold
ORDER BY i.store_id, i.quantity_on_hand ASC;

-- Requirement 9: Suggested reorder quantity.
SELECT 
    i.store_id,
    p.upc,
    p.product_name,
    i.quantity_on_hand,
    i.target_stock_level,
    i.target_stock_level - i.quantity_on_hand AS suggested_reorder_quantity
FROM inventory i, product p
WHERE i.upc = p.upc
AND i.quantity_on_hand < i.target_stock_level
ORDER BY i.store_id, suggested_reorder_quantity DESC;

-- Requirement 10: Sales by brand.
SELECT 
    b.brand_name,
    SUM(li.quantity_purchased) AS total_units_sold,
    SUM(li.quantity_purchased * li.unit_price_sold) AS total_revenue
FROM brand b, product p, line_item li
WHERE b.brand_id = p.brand_id
AND p.upc = li.upc
GROUP BY b.brand_id, b.brand_name
ORDER BY total_revenue DESC;

-- Requriment 11: Sales by category.
SELECT 
    c.category_name,
    SUM(li.quantity_purchased) AS total_units_sold,
    SUM(li.quantity_purchased * li.unit_price_sold) AS total_revenue
FROM category c, product_category_map pcm, product p, line_item li
WHERE c.category_id = pcm.category_id
AND pcm.upc = p.upc
AND p.upc = li.upc
GROUP BY c.category_id, c.category_name
ORDER BY total_revenue DESC;

-- Requirment 12: Customer purchase history for registered customers only.
SELECT 
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    st.transaction_id,
    st.transaction_date,
    p.product_name,
    li.quantity_purchased,
    li.unit_price_sold
FROM customer cu, sale_transaction st, line_item li, product p
WHERE cu.customer_id = st.customer_id
AND st.transaction_id = li.transaction_id
AND li.upc = p.upc
ORDER BY cu.customer_id, st.transaction_date;

-- Requirment 13: Anonymous customer transactions.
SELECT 
    st.transaction_id,
    st.store_id,
    st.transaction_date,
    st.transaction_time,
    st.total_amount,
    st.payment_method
FROM sale_transaction st
WHERE st.customer_id IS NULL
ORDER BY st.transaction_date, st.transaction_time;
