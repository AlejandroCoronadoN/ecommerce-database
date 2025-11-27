-- ============================================================================
-- SAMPLE INITIALIZATION DATA
-- This file contains sample data to demonstrate the multi-region,
-- multi-channel e-commerce system
-- ============================================================================

-- ============================================================================
-- 1. CREATE SAMPLE USERS
-- ============================================================================

INSERT INTO users (username, email, password_hash, phone, user_type, status) VALUES
    ('admin', 'admin@globalshop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYL0H4YeuQu', '+1-555-0100', 'INTERNAL', 'ACTIVE'),
    ('ops_manager', 'ops@globalshop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYL0H4YeuQu', '+1-555-0101', 'INTERNAL', 'ACTIVE'),
    ('inventory_us', 'inventory.us@globalshop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYL0H4YeuQu', '+1-555-0102', 'INTERNAL', 'ACTIVE'),
    ('inventory_eu', 'inventory.eu@globalshop.com', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5GyYL0H4YeuQu', '+44-555-0103', 'INTERNAL', 'ACTIVE'),
    ('john_doe', 'john.doe@email.com', NULL, '+1-555-1000', 'EXTERNAL', 'ACTIVE'),
    ('jane_smith', 'jane.smith@email.com', NULL, '+44-555-2000', 'EXTERNAL', 'ACTIVE'),
    ('carlos_garcia', 'carlos.garcia@email.com', NULL, '+52-555-3000', 'EXTERNAL', 'ACTIVE');

-- Assign roles to users
INSERT INTO user_roles (user_id, role_id) VALUES
    (1, 1), -- admin -> SUPER_ADMIN
    (2, 4), -- ops_manager -> OPERATIONS
    (3, 5), -- inventory_us -> INVENTORY_MANAGER
    (4, 5), -- inventory_eu -> INVENTORY_MANAGER
    (5, 7), -- john_doe -> CUSTOMER
    (6, 7), -- jane_smith -> CUSTOMER
    (7, 7); -- carlos_garcia -> CUSTOMER

-- ============================================================================
-- 2. CREATE SAMPLE STORE
-- ============================================================================

INSERT INTO stores (store_name, store_code, owner_user_id, primary_region_id, primary_currency_id, primary_language_id, status, store_email, store_phone, tax_id)
VALUES
    ('Global Fashion Hub', 'GFH-MAIN', 1, 1, 1, 1, 'ACTIVE', 'contact@globalfashionhub.com', '+1-555-FASHION', 'TAX-US-123456789');

-- Map store to regions it operates in
INSERT INTO store_regions (store_id, region_id, is_primary, ships_to) VALUES
    (1, 1, TRUE, TRUE),   -- US-EAST (primary)
    (1, 2, FALSE, TRUE),  -- US-WEST
    (1, 3, FALSE, TRUE),  -- US-CENTRAL
    (1, 4, FALSE, TRUE),  -- CA-ON
    (1, 5, FALSE, TRUE),  -- CA-BC
    (1, 6, FALSE, TRUE),  -- UK
    (1, 7, FALSE, TRUE),  -- EU-WEST
    (1, 8, FALSE, TRUE),  -- EU-CENTRAL
    (1, 9, FALSE, TRUE),  -- AU-EAST
    (1, 13, FALSE, TRUE); -- MX

-- ============================================================================
-- 3. CREATE STORE CHANNELS
-- ============================================================================

-- Online Store - US
INSERT INTO store_channels (store_id, channel_type_id, channel_name, channel_code, region_id, currency_id, language_id, status, channel_url, configuration)
VALUES
    (1, 1, 'US Online Store', 'US-ONLINE', 1, 1, 1, 'ACTIVE', 'https://us.globalfashionhub.com', '{"theme": "modern", "checkout_type": "standard"}'),
    (1, 1, 'UK Online Store', 'UK-ONLINE', 6, 3, 1, 'ACTIVE', 'https://uk.globalfashionhub.com', '{"theme": "modern", "checkout_type": "standard"}'),
    (1, 1, 'EU Online Store', 'EU-ONLINE', 7, 2, 3, 'ACTIVE', 'https://eu.globalfashionhub.com', '{"theme": "modern", "checkout_type": "standard"}'),
    (1, 1, 'Mexico Online Store', 'MX-ONLINE', 13, 9, 2, 'ACTIVE', 'https://mx.globalfashionhub.com', '{"theme": "modern", "checkout_type": "standard"}');

-- POS Channels
INSERT INTO store_channels (store_id, channel_type_id, channel_name, channel_code, region_id, currency_id, language_id, status, configuration)
VALUES
    (1, 2, 'New York Flagship Store', 'NYC-POS', 1, 1, 1, 'ACTIVE', '{"pos_system": "square", "location": "Manhattan"}'),
    (1, 2, 'London Store', 'LDN-POS', 6, 3, 1, 'ACTIVE', '{"pos_system": "square", "location": "Oxford Street"}'),
    (1, 2, 'Paris Store', 'PAR-POS', 7, 2, 3, 'ACTIVE', '{"pos_system": "square", "location": "Champs-Élysées"}');

-- Social Media and Marketplace Channels
INSERT INTO store_channels (store_id, channel_type_id, channel_name, channel_code, region_id, currency_id, language_id, status, configuration)
VALUES
    (1, 4, 'Instagram Shop - US', 'IG-US', 1, 1, 1, 'ACTIVE', '{"platform": "instagram", "handle": "@globalfashionhub"}'),
    (1, 5, 'Amazon US', 'AMZ-US', 1, 1, 1, 'ACTIVE', '{"marketplace": "amazon", "seller_id": "A1B2C3D4E5"}'),
    (1, 5, 'Amazon UK', 'AMZ-UK', 6, 3, 1, 'ACTIVE', '{"marketplace": "amazon", "seller_id": "A1B2C3D4E5"}');

-- ============================================================================
-- 4. CREATE LOCATIONS (WAREHOUSES & STORES)
-- ============================================================================

INSERT INTO locations (store_id, region_id, location_name, location_code, location_type, address_line1, city, state, postal_code, country_code, is_active, fulfills_online_orders)
VALUES
    (1, 1, 'New Jersey Fulfillment Center', 'NJ-FC-01', 'FULFILLMENT_CENTER', '123 Warehouse Blvd', 'Newark', 'NJ', '07102', 'USA', TRUE, TRUE),
    (1, 2, 'California Distribution Center', 'CA-DC-01', 'WAREHOUSE', '456 Logistics Way', 'Los Angeles', 'CA', '90001', 'USA', TRUE, TRUE),
    (1, 1, 'NYC Flagship Retail', 'NYC-RETAIL-01', 'RETAIL', '789 Fifth Avenue', 'New York', 'NY', '10022', 'USA', TRUE, TRUE),
    (1, 6, 'UK Fulfillment Centre', 'UK-FC-01', 'FULFILLMENT_CENTER', '321 Commerce Park', 'London', 'England', 'E1 6AN', 'GBR', TRUE, TRUE),
    (1, 6, 'London Retail Store', 'LDN-RETAIL-01', 'RETAIL', '555 Oxford Street', 'London', 'England', 'W1C 1AP', 'GBR', TRUE, FALSE),
    (1, 7, 'Paris Warehouse', 'PAR-WH-01', 'WAREHOUSE', '100 Rue du Commerce', 'Paris', 'Île-de-France', '75015', 'FRA', TRUE, TRUE),
    (1, 7, 'Paris Retail Store', 'PAR-RETAIL-01', 'RETAIL', '200 Avenue des Champs-Élysées', 'Paris', 'Île-de-France', '75008', 'FRA', TRUE, FALSE),
    (1, 13, 'Mexico City Warehouse', 'MX-WH-01', 'WAREHOUSE', 'Av. Insurgentes Sur 1234', 'Mexico City', 'CDMX', '03900', 'MEX', TRUE, TRUE);

-- Link channels to locations for fulfillment
INSERT INTO channel_locations (channel_id, location_id, priority) VALUES
    -- US Online Store fulfills from NJ and CA
    (1, 1, 1), -- NJ primary
    (1, 2, 2), -- CA secondary
    -- UK Online Store fulfills from UK FC
    (2, 4, 1),
    -- EU Online Store fulfills from Paris and UK
    (3, 6, 1), -- Paris primary
    (3, 4, 2), -- UK secondary
    -- MX Online Store fulfills from Mexico warehouse
    (4, 8, 1),
    -- POS locations fulfill from their own retail stores
    (5, 3, 1), -- NYC POS -> NYC Retail
    (6, 5, 1), -- London POS -> London Retail
    (7, 7, 1), -- Paris POS -> Paris Retail
    -- Amazon US fulfills from NJ
    (9, 1, 1),
    -- Amazon UK fulfills from UK FC
    (10, 4, 1);

-- ============================================================================
-- 5. CREATE PRODUCT CATALOG
-- ============================================================================

-- Product Categories
INSERT INTO product_categories (store_id, category_name, parent_category_id, description, sort_order, is_active) VALUES
    (1, 'Clothing', NULL, 'All clothing items', 1, TRUE),
    (1, 'Mens Clothing', 1, 'Clothing for men', 1, TRUE),
    (1, 'Womens Clothing', 1, 'Clothing for women', 2, TRUE),
    (1, 'Accessories', NULL, 'Fashion accessories', 2, TRUE),
    (1, 'Footwear', NULL, 'Shoes and footwear', 3, TRUE);

-- Products
INSERT INTO products (store_id, product_name, product_code, category_id, description, unit, status, track_inventory) VALUES
    (1, 'Classic Cotton T-Shirt', 'TSHIRT-CLASSIC-001', 2, 'Premium cotton t-shirt with modern fit', 'piece', 'ACTIVE', TRUE),
    (1, 'Designer Denim Jeans', 'JEANS-DENIM-001', 2, 'Stylish denim jeans with stretch comfort', 'piece', 'ACTIVE', TRUE),
    (1, 'Summer Floral Dress', 'DRESS-FLORAL-001', 3, 'Light and breezy summer dress', 'piece', 'ACTIVE', TRUE),
    (1, 'Leather Crossbody Bag', 'BAG-LEATHER-001', 4, 'Genuine leather crossbody bag', 'piece', 'ACTIVE', TRUE),
    (1, 'Running Sneakers', 'SHOES-SNEAKER-001', 5, 'Lightweight running sneakers', 'pair', 'ACTIVE', TRUE);

-- Product Options
INSERT INTO product_options (product_id, option_name, option_value) VALUES
    (1, 'Size', 'Small'), (1, 'Size', 'Medium'), (1, 'Size', 'Large'), (1, 'Size', 'XL'),
    (1, 'Color', 'White'), (1, 'Color', 'Black'), (1, 'Color', 'Navy'),
    (2, 'Size', '28'), (2, 'Size', '30'), (2, 'Size', '32'), (2, 'Size', '34'),
    (2, 'Color', 'Blue'), (2, 'Color', 'Black'),
    (3, 'Size', 'XS'), (3, 'Size', 'S'), (3, 'Size', 'M'), (3, 'Size', 'L'),
    (3, 'Color', 'Floral-Blue'), (3, 'Color', 'Floral-Pink'),
    (4, 'Color', 'Brown'), (4, 'Color', 'Black'), (4, 'Color', 'Tan'),
    (5, 'Size', 'US 7'), (5, 'Size', 'US 8'), (5, 'Size', 'US 9'), (5, 'Size', 'US 10'),
    (5, 'Color', 'White'), (5, 'Color', 'Black');

-- Product Variants (creating a subset for demonstration)
INSERT INTO product_variants (product_id, variant_name, sku, barcode, weight, weight_unit, requires_shipping, is_active) VALUES
    -- T-Shirt variants
    (1, 'Small / White', 'TSHIRT-CLASSIC-001-SM-WHT', '1234567890001', 0.200, 'kg', TRUE, TRUE),
    (1, 'Medium / White', 'TSHIRT-CLASSIC-001-MD-WHT', '1234567890002', 0.220, 'kg', TRUE, TRUE),
    (1, 'Large / Black', 'TSHIRT-CLASSIC-001-LG-BLK', '1234567890003', 0.240, 'kg', TRUE, TRUE),
    (1, 'XL / Navy', 'TSHIRT-CLASSIC-001-XL-NVY', '1234567890004', 0.260, 'kg', TRUE, TRUE),
    -- Jeans variants
    (2, '30 / Blue', 'JEANS-DENIM-001-30-BLU', '1234567890011', 0.600, 'kg', TRUE, TRUE),
    (2, '32 / Blue', 'JEANS-DENIM-001-32-BLU', '1234567890012', 0.620, 'kg', TRUE, TRUE),
    (2, '32 / Black', 'JEANS-DENIM-001-32-BLK', '1234567890013', 0.620, 'kg', TRUE, TRUE),
    -- Dress variants
    (3, 'S / Floral-Blue', 'DRESS-FLORAL-001-S-FBLU', '1234567890021', 0.300, 'kg', TRUE, TRUE),
    (3, 'M / Floral-Pink', 'DRESS-FLORAL-001-M-FPNK', '1234567890022', 0.320, 'kg', TRUE, TRUE),
    -- Bag variants
    (4, 'Brown', 'BAG-LEATHER-001-BRN', '1234567890031', 0.800, 'kg', TRUE, TRUE),
    (4, 'Black', 'BAG-LEATHER-001-BLK', '1234567890032', 0.800, 'kg', TRUE, TRUE),
    -- Sneaker variants
    (5, 'US 8 / White', 'SHOES-SNEAKER-001-8-WHT', '1234567890041', 0.450, 'kg', TRUE, TRUE),
    (5, 'US 9 / Black', 'SHOES-SNEAKER-001-9-BLK', '1234567890042', 0.470, 'kg', TRUE, TRUE);

-- ============================================================================
-- 6. PRICING STRATEGY
-- ============================================================================

-- Base pricing in USD
INSERT INTO product_pricing (variant_id, currency_id, base_price, compare_at_price, cost_per_item, status) VALUES
    (1, 1, 29.99, 39.99, 12.00, 'ACTIVE'),
    (2, 1, 29.99, 39.99, 12.00, 'ACTIVE'),
    (3, 1, 29.99, 39.99, 12.00, 'ACTIVE'),
    (4, 1, 29.99, 39.99, 12.00, 'ACTIVE'),
    (5, 1, 89.99, 119.99, 35.00, 'ACTIVE'),
    (6, 1, 89.99, 119.99, 35.00, 'ACTIVE'),
    (7, 1, 89.99, 119.99, 35.00, 'ACTIVE'),
    (8, 1, 59.99, 79.99, 22.00, 'ACTIVE'),
    (9, 1, 59.99, 79.99, 22.00, 'ACTIVE'),
    (10, 1, 149.99, 199.99, 60.00, 'ACTIVE'),
    (11, 1, 149.99, 199.99, 60.00, 'ACTIVE'),
    (12, 1, 79.99, 99.99, 30.00, 'ACTIVE'),
    (13, 1, 79.99, 99.99, 30.00, 'ACTIVE');

-- Regional pricing for UK (different prices in GBP)
INSERT INTO regional_pricing (variant_id, region_id, currency_id, regional_price, compare_at_price) VALUES
    (1, 6, 3, 24.99, 32.99),
    (2, 6, 3, 24.99, 32.99),
    (5, 6, 3, 74.99, 99.99),
    (10, 6, 3, 124.99, 164.99);

-- Regional pricing for EU (prices in EUR)
INSERT INTO regional_pricing (variant_id, region_id, currency_id, regional_price, compare_at_price) VALUES
    (1, 7, 2, 27.99, 36.99),
    (2, 7, 2, 27.99, 36.99),
    (5, 7, 2, 82.99, 109.99),
    (10, 7, 2, 139.99, 184.99);

-- Channel-specific pricing (POS might have different pricing)
INSERT INTO channel_pricing (variant_id, channel_id, channel_price, compare_at_price) VALUES
    (1, 5, 34.99, 39.99), -- NYC POS - slightly higher retail price
    (5, 5, 99.99, 119.99);

-- ============================================================================
-- 7. INVENTORY ALLOCATION
-- ============================================================================

-- NJ Fulfillment Center
INSERT INTO inventory_items (variant_id, location_id, quantity_available, quantity_committed, quantity_incoming, reorder_point, reorder_quantity) VALUES
    (1, 1, 500, 0, 200, 100, 300),
    (2, 1, 450, 0, 150, 100, 300),
    (3, 1, 300, 0, 100, 80, 250),
    (4, 1, 250, 0, 0, 80, 250),
    (5, 1, 200, 0, 100, 50, 200),
    (6, 1, 180, 0, 100, 50, 200),
    (7, 1, 150, 0, 50, 50, 200),
    (8, 1, 120, 0, 80, 40, 150),
    (9, 1, 110, 0, 70, 40, 150),
    (10, 1, 80, 0, 40, 20, 100),
    (11, 1, 75, 0, 35, 20, 100),
    (12, 1, 150, 0, 50, 50, 150),
    (13, 1, 140, 0, 50, 50, 150);

-- CA Distribution Center
INSERT INTO inventory_items (variant_id, location_id, quantity_available, quantity_committed, quantity_incoming, reorder_point, reorder_quantity) VALUES
    (1, 2, 300, 0, 100, 80, 200),
    (2, 2, 280, 0, 80, 80, 200),
    (5, 2, 150, 0, 50, 40, 150),
    (12, 2, 100, 0, 30, 30, 100);

-- UK Fulfillment Centre
INSERT INTO inventory_items (variant_id, location_id, quantity_available, quantity_committed, quantity_incoming, reorder_point, reorder_quantity) VALUES
    (1, 4, 400, 0, 150, 100, 300),
    (2, 4, 350, 0, 120, 100, 300),
    (3, 4, 250, 0, 80, 70, 200),
    (5, 4, 180, 0, 80, 50, 200),
    (10, 4, 60, 0, 30, 20, 80);

-- Paris Warehouse
INSERT INTO inventory_items (variant_id, location_id, quantity_available, quantity_committed, quantity_incoming, reorder_point, reorder_quantity) VALUES
    (1, 6, 350, 0, 120, 90, 250),
    (2, 6, 300, 0, 100, 90, 250),
    (8, 6, 90, 0, 60, 30, 120),
    (9, 6, 85, 0, 55, 30, 120);

-- NYC Retail Store (smaller quantities)
INSERT INTO inventory_items (variant_id, location_id, quantity_available, quantity_committed, quantity_incoming, reorder_point, reorder_quantity) VALUES
    (1, 3, 50, 0, 0, 10, 30),
    (2, 3, 45, 0, 0, 10, 30),
    (3, 3, 40, 0, 0, 10, 30),
    (10, 3, 15, 0, 0, 5, 15);

-- ============================================================================
-- 8. CREATE SAMPLE CUSTOMERS
-- ============================================================================

INSERT INTO customers (user_id, store_id, first_name, last_name, preferred_language_id, preferred_currency_id, marketing_opt_in) VALUES
    (5, 1, 'John', 'Doe', 1, 1, TRUE),
    (6, 1, 'Jane', 'Smith', 1, 3, TRUE),
    (7, 1, 'Carlos', 'Garcia', 2, 9, FALSE);

-- Customer Addresses
INSERT INTO customer_addresses (customer_id, address_type, first_name, last_name, address_line1, city, state, postal_code, country_code, phone, is_default) VALUES
    (1, 'BOTH', 'John', 'Doe', '123 Main Street', 'New York', 'NY', '10001', 'USA', '+1-555-1000', TRUE),
    (2, 'BOTH', 'Jane', 'Smith', '456 High Street', 'London', 'England', 'SW1A 1AA', 'GBR', '+44-555-2000', TRUE),
    (3, 'BOTH', 'Carlos', 'Garcia', 'Av. Reforma 789', 'Mexico City', 'CDMX', '06600', 'MEX', '+52-555-3000', TRUE);

-- ============================================================================
-- 9. MEMBERSHIP TIERS
-- ============================================================================

INSERT INTO membership_tiers (store_id, tier_name, tier_level, duration_months, membership_fee, discount_value, discount_type, benefits, is_active) VALUES
    (1, 'Bronze Member', 1, 3, 0.00, 5.00, 'PERCENTAGE', 'Free shipping on orders over $50', TRUE),
    (1, 'Silver Member', 2, 6, 29.99, 10.00, 'PERCENTAGE', 'Free shipping, early access to sales', TRUE),
    (1, 'Gold Member', 3, 12, 99.99, 15.00, 'PERCENTAGE', 'Free shipping, early access, exclusive products, priority support', TRUE);

-- Assign memberships to customers
INSERT INTO customer_memberships (customer_id, membership_tier_id, status, started_at, expires_at) VALUES
    (1, 2, 'ACTIVE', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '6 months'),
    (2, 3, 'ACTIVE', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '12 months');

-- ============================================================================
-- 10. SAMPLE DISCOUNTS
-- ============================================================================

INSERT INTO discounts (store_id, discount_type_id, discount_code, discount_name, value, value_type, applies_to, minimum_purchase_amount, usage_limit, valid_from, valid_until, is_active) VALUES
    (1, 1, 'WELCOME10', 'Welcome Discount', 10.00, 'PERCENTAGE', 'ORDER', 50.00, NULL, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '30 days', TRUE),
    (1, 1, 'SUMMER25', 'Summer Sale', 25.00, 'PERCENTAGE', 'PRODUCT', NULL, 1000, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '90 days', TRUE),
    (1, 2, NULL, 'Free Shipping Over $100', 0.00, 'PERCENTAGE', 'SHIPPING', 100.00, NULL, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP + INTERVAL '365 days', TRUE);

-- ============================================================================
-- 11. SHIPPING CONFIGURATION
-- ============================================================================

INSERT INTO shipping_zones (store_id, zone_name) VALUES
    (1, 'United States'),
    (1, 'Canada'),
    (1, 'United Kingdom'),
    (1, 'European Union'),
    (1, 'Rest of World');

INSERT INTO shipping_zone_regions (zone_id, region_id) VALUES
    (1, 1), (1, 2), (1, 3), -- US zones
    (2, 4), (2, 5),         -- Canada zones
    (3, 6),                 -- UK
    (4, 7), (4, 8),         -- EU zones
    (5, 9), (5, 10), (5, 11), (5, 12), (5, 13); -- Rest of world

INSERT INTO shipping_rates (zone_id, rate_name, rate_type, price, currency_id, estimated_days_min, estimated_days_max) VALUES
    (1, 'Standard Shipping', 'FLAT', 5.99, 1, 5, 7),
    (1, 'Express Shipping', 'FLAT', 14.99, 1, 2, 3),
    (2, 'Standard Shipping', 'FLAT', 12.99, 4, 7, 10),
    (3, 'Standard Shipping', 'FLAT', 4.99, 3, 3, 5),
    (3, 'Express Shipping', 'FLAT', 9.99, 3, 1, 2),
    (4, 'Standard Shipping', 'FLAT', 5.99, 2, 5, 7),
    (5, 'International Shipping', 'FLAT', 24.99, 1, 14, 21);

-- ============================================================================
-- Success message
-- ============================================================================

DO $$
BEGIN
    RAISE NOTICE '=================================================================';
    RAISE NOTICE 'E-COMMERCE DATABASE INITIALIZATION COMPLETE';
    RAISE NOTICE '=================================================================';
    RAISE NOTICE 'Sample data created:';
    RAISE NOTICE '  - 1 Store: Global Fashion Hub';
    RAISE NOTICE '  - 10 Sales Channels (Online stores, POS, Marketplaces)';
    RAISE NOTICE '  - 8 Locations across US, UK, EU, Mexico';
    RAISE NOTICE '  - 5 Products with 13 variants';
    RAISE NOTICE '  - Multi-region inventory allocation';
    RAISE NOTICE '  - Regional pricing in USD, GBP, EUR, MXN';
    RAISE NOTICE '  - 3 Sample customers with addresses';
    RAISE NOTICE '  - Membership tiers and shipping zones';
    RAISE NOTICE '=================================================================';
    RAISE NOTICE 'Connection details for DBeaver:';
    RAISE NOTICE '  Host: localhost';
    RAISE NOTICE '  Port: 5432';
    RAISE NOTICE '  Database: ecommerce_db';
    RAISE NOTICE '  Username: ecommerce_admin';
    RAISE NOTICE '  Password: ecommerce_secure_password_2024';
    RAISE NOTICE '=================================================================';
END $$;
