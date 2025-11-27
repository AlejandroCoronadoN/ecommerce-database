# Multi-Region, Multi-Channel E-Commerce Database System

A comprehensive, production-ready database schema inspired by Shopify's architecture, designed to support complex e-commerce operations across multiple regions, sales channels, and inventory locations.

## Table of Contents
- [Overview](#overview)
- [Key Features](#key-features)
- [Architecture Concepts](#architecture-concepts)
- [Quick Start](#quick-start)
- [Database Schema](#database-schema)
- [Complex Relationships](#complex-relationships)
- [Common Use Cases](#common-use-cases)
- [Sample Queries](#sample-queries)

## Overview

This database system supports sophisticated e-commerce operations including:
- **Multi-store management** - Multiple business entities in one system
- **Multi-channel sales** - Online stores, POS, marketplaces, social media
- **Regional inventory** - Location-based stock management with different inventory per region
- **International commerce** - Multi-currency, multi-language, regional pricing
- **Complex fulfillment** - Channel-specific inventory allocation and fulfillment strategies

### What Makes This System Complex

Unlike traditional e-commerce databases, this system handles:

1. **Divergent Regional Inventory**: The same product can have different stock levels in different warehouses, and each sales channel can fulfill orders from specific locations
2. **Store-Channel Hierarchy**: A store can have multiple sales channels, each with its own configuration, pricing, and fulfillment rules
3. **Regional Pricing Strategies**: Products can have different prices based on region, currency, or sales channel
4. **Complex Fulfillment Logic**: Orders can be fulfilled from multiple locations with priority-based allocation

## Key Features

### 1. Store Architecture
- **Stores** represent business entities (merchants/brands)
- Each store can operate in multiple regions
- Support for multi-tenant SaaS architecture

### 2. Sales Channels
Multiple channel types per store:
- **Online Store** - Web storefronts (us.store.com, uk.store.com)
- **POS (Point of Sale)** - Physical retail locations
- **Mobile App** - Native mobile applications
- **Social Media** - Instagram Shop, Facebook Marketplace
- **Marketplaces** - Amazon, eBay, Etsy integrations
- **Wholesale** - B2B channels

Each channel can have:
- Independent pricing strategies
- Different inventory allocation
- Region-specific configuration
- Custom currency and language

### 3. Regional Inventory Management

**Locations** represent physical warehouses or stores:
- Fulfillment Centers (large-scale warehousing)
- Distribution Centers (regional hubs)
- Retail Stores (physical shops with inventory)
- Dropship Partners (third-party fulfillment)

**Inventory Complexity**:
- Same product → Different quantities → Different locations
- Channels linked to specific locations for fulfillment
- Priority-based allocation (primary/secondary warehouses)
- Real-time tracking: available, committed, incoming, damaged

### 4. International Support
- **13 predefined regions** (US-East, US-West, UK, EU, Asia, etc.)
- **9 currencies** with exchange rates
- **10 languages** including RTL support (Arabic)
- Regional pricing overrides

### 5. Advanced Product Catalog
- Products with unlimited variants (size, color, material)
- Product options and variant combinations
- SKU and barcode management
- Regional product availability
- Channel-specific product visibility

### 6. Pricing Strategies
Three-tier pricing system:
1. **Base Pricing** - Default price per currency
2. **Regional Pricing** - Override for specific regions (e.g., EU pricing)
3. **Channel Pricing** - Override for specific sales channels (e.g., POS markup)

### 7. Order Management
- Multi-channel order capture
- Complex fulfillment workflows
- Split fulfillment from multiple locations
- Financial status tracking (authorized, paid, refunded)
- Fulfillment status tracking (unfulfilled, partial, complete)

### 8. Returns & Refunds
- Product-level returns
- Multiple return reasons and conditions
- Approval workflows
- Automatic inventory restocking
- Partial refunds and replacements

## Architecture Concepts

### The Store → Channel → Location Hierarchy

```
Store (Global Fashion Hub)
├── Channel: US Online Store (us.store.com)
│   ├── Region: US-East
│   ├── Currency: USD
│   ├── Fulfills from:
│   │   ├── [Priority 1] NJ Fulfillment Center
│   │   └── [Priority 2] CA Distribution Center
│   └── Pricing: Base USD pricing
├── Channel: NYC Flagship POS
│   ├── Region: US-East
│   ├── Currency: USD
│   ├── Fulfills from:
│   │   └── [Priority 1] NYC Retail Store (local inventory)
│   └── Pricing: Channel-specific markup
├── Channel: UK Online Store (uk.store.com)
│   ├── Region: UK
│   ├── Currency: GBP
│   ├── Fulfills from:
│   │   └── [Priority 1] UK Fulfillment Centre
│   └── Pricing: Regional GBP pricing
└── Channel: Amazon US
    ├── Region: US-East
    ├── Currency: USD
    ├── Fulfills from:
    │   └── [Priority 1] NJ Fulfillment Center
    └── Pricing: Base USD pricing
```

### Divergent Regional Inventory Example

**Product**: Classic Cotton T-Shirt (Medium/White)

| Location | Region | Quantity Available | Quantity Committed | Fulfills Channels |
|----------|--------|-------------------:|-------------------:|-------------------|
| NJ Fulfillment Center | US-East | 450 | 25 | US Online, Amazon US |
| CA Distribution Center | US-West | 280 | 10 | US Online (backup) |
| UK Fulfillment Centre | UK | 350 | 15 | UK Online |
| Paris Warehouse | EU-West | 300 | 8 | EU Online |
| NYC Retail Store | US-East | 45 | 0 | NYC POS only |

**Key Insight**: The same product variant exists in multiple locations with different quantities, and each sales channel knows which locations it can pull inventory from.

### Multi-Currency, Multi-Price Example

**Product**: Designer Denim Jeans (Size 32/Blue)

| Price Type | Region/Channel | Currency | Price | Compare At |
|------------|----------------|----------|------:|--------:|
| Base Price | - | USD | $89.99 | $119.99 |
| Regional Price | UK | GBP | £74.99 | £99.99 |
| Regional Price | EU-West | EUR | €82.99 | €109.99 |
| Channel Price | NYC POS | USD | $99.99 | $119.99 |

**Pricing Logic**:
1. Check if channel-specific pricing exists → Use it
2. Else check if regional pricing exists → Use it
3. Else use base pricing in appropriate currency

## Quick Start

### Prerequisites
- Docker Desktop installed
- DBeaver (or any PostgreSQL client)

### 1. Start the Database

```bash
# Clone or navigate to the repository
cd /path/to/ecommerce-database

# Start PostgreSQL
docker-compose up -d

# Verify it's running
docker ps
```

### 2. Connect with DBeaver

**Connection Details**:
- **Host**: `localhost`
- **Port**: `5434`
- **Database**: `ecommerce_db`
- **Username**: `ecommerce_admin`
- **Password**: `ecommerce_secure_password_2024`

See [DEPLOYMENT.md](DEPLOYMENT.md) for detailed connection instructions.

### 3. Explore the Database

The database comes pre-loaded with sample data:
- 1 Store: "Global Fashion Hub"
- 10 Sales Channels (4 online stores, 3 POS, 2 marketplaces, 1 social media)
- 8 Locations across US, UK, EU, and Mexico
- 5 Products with 13 variants
- Complete inventory allocation across all locations
- 3 Sample customers
- Regional pricing in USD, GBP, EUR, MXN

## Database Schema

### Core Tables (56 Total)

#### 1. User Management (5 tables)
- `users` - System and customer users
- `roles` - Role definitions (Admin, Operations, Customer, etc.)
- `user_roles` - User-role assignments
- `internal_user_login_audit` - Staff login tracking
- `external_user_login_audit` - Customer login tracking

#### 2. Store & Channel Architecture (7 tables)
- `stores` - Merchant/business entities
- `store_channels` - Sales channels (Online, POS, Marketplace, etc.)
- `channel_types` - Channel type definitions
- `store_regions` - Regions where store operates
- `channel_locations` - Links channels to fulfillment locations
- `regions` - Geographic regions (13 predefined)
- `currencies` - Supported currencies (9 predefined)
- `languages` - Supported languages (10 predefined)

#### 3. Location & Inventory (6 tables)
- `locations` - Warehouses, stores, fulfillment centers
- `inventory_items` - Stock levels per variant per location
- `inventory_transfers` - Stock transfers between locations
- `inventory_transfer_items` - Items in transfer
- `inventory_adjustments` - Stock adjustments (damage, recount, etc.)

#### 4. Product Catalog (7 tables)
- `products` - Base products
- `product_categories` - Hierarchical categories
- `product_variants` - SKU-level variants (size/color combinations)
- `product_options` - Option definitions (Size: S, M, L)
- `variant_options` - Links variants to their options
- `product_attributes` - Additional product metadata
- `product_images` - Product imagery

#### 5. Pricing (3 tables)
- `product_pricing` - Base prices per currency
- `regional_pricing` - Region-specific price overrides
- `channel_pricing` - Channel-specific price overrides

#### 6. Customer Management (4 tables)
- `customers` - Customer profiles
- `customer_addresses` - Billing/shipping addresses
- `customer_memberships` - Membership tier assignments
- `membership_tiers` - Membership program definitions

#### 7. Order Management (7 tables)
- `orders` - Order headers
- `order_line_items` - Products in orders
- `order_fulfillments` - Fulfillment batches
- `order_fulfillment_items` - Items in each fulfillment
- `order_tracking` - Status history
- `order_transactions` - Payment transactions
- `order_discounts` - Applied discounts

#### 8. Shipping (4 tables)
- `shipping_zones` - Shipping zone definitions
- `shipping_zone_regions` - Regions in each zone
- `shipping_rates` - Rates per zone
- `order_shipping_lines` - Shipping charges on orders

#### 9. Returns & Refunds (3 tables)
- `order_returns` - Return requests
- `order_return_items` - Items being returned
- `return_approvals` - Return approval workflow

#### 10. Discounts & Promotions (5 tables)
- `discounts` - Discount definitions
- `discount_types` - Discount type classifications
- `discount_products` - Products eligible for discount
- `discount_channels` - Channels where discount applies

#### 11. Loyalty & Membership (3 tables)
- `loyalty_points` - Customer points balance
- `loyalty_transactions` - Points earned/redeemed
- `membership_tiers` - Membership levels

#### 12. Analytics (2 tables)
- `channel_analytics` - Daily channel performance
- `product_analytics` - Product performance per channel

## Complex Relationships

### 1. Multi-Location Fulfillment

**Scenario**: Customer orders from UK Online Store

```sql
-- Order placed on UK Online Store
INSERT INTO orders (store_id, channel_id, customer_id, ...)
VALUES (1, 2, 5, ...);

-- System checks channel_locations to find fulfillment locations
SELECT cl.location_id, cl.priority, l.location_name
FROM channel_locations cl
JOIN locations l ON cl.location_id = l.id
WHERE cl.channel_id = 2
ORDER BY cl.priority;

-- Result: UK Fulfillment Centre (Priority 1)

-- System checks inventory at that location
SELECT ii.quantity_available, ii.quantity_committed
FROM inventory_items ii
WHERE ii.variant_id = 5 AND ii.location_id = 4;

-- If sufficient stock exists, commit inventory
UPDATE inventory_items
SET quantity_committed = quantity_committed + order_quantity
WHERE variant_id = 5 AND location_id = 4;
```

### 2. Dynamic Pricing Resolution

**Scenario**: Display product price on EU Online Store

```sql
-- Step 1: Try channel-specific pricing
SELECT channel_price
FROM channel_pricing
WHERE variant_id = 5 AND channel_id = 3;
-- Result: NULL (no channel override)

-- Step 2: Try regional pricing
SELECT regional_price, currency_id
FROM regional_pricing rp
JOIN store_channels sc ON sc.region_id = rp.region_id
WHERE rp.variant_id = 5 AND sc.id = 3;
-- Result: €82.99 EUR

-- Step 3: Fallback to base pricing (if steps 1-2 fail)
SELECT base_price, currency_id
FROM product_pricing pp
JOIN store_channels sc ON sc.currency_id = pp.currency_id
WHERE pp.variant_id = 5 AND sc.id = 3;
```

### 3. Inventory Transfer Between Regions

**Scenario**: Transfer stock from US to UK

```sql
-- Create transfer
INSERT INTO inventory_transfers
(from_location_id, to_location_id, transfer_status, initiated_by_user_id)
VALUES (1, 4, 'IN_TRANSIT', 2);

-- Add items to transfer
INSERT INTO inventory_transfer_items (transfer_id, variant_id, quantity)
VALUES (1, 5, 50);

-- Reduce inventory at source
UPDATE inventory_items
SET quantity_available = quantity_available - 50
WHERE variant_id = 5 AND location_id = 1;

-- When transfer completes, increase at destination
UPDATE inventory_items
SET quantity_available = quantity_available + 50
WHERE variant_id = 5 AND location_id = 4;

UPDATE inventory_transfers
SET transfer_status = 'COMPLETED', completed_at = CURRENT_TIMESTAMP
WHERE id = 1;
```

## Common Use Cases

### Use Case 1: Adding a New Sales Channel

**Scenario**: Launch Instagram Shop for Mexico

```sql
-- 1. Create the channel
INSERT INTO store_channels
(store_id, channel_type_id, channel_name, channel_code, region_id, currency_id, language_id, configuration)
VALUES
(1, 4, 'Instagram Shop - Mexico', 'IG-MX', 13, 9, 2,
 '{"platform": "instagram", "handle": "@globalfashionhub_mx"}');

-- 2. Link to fulfillment location
INSERT INTO channel_locations (channel_id, location_id, priority)
VALUES (11, 8, 1);  -- Mexico City Warehouse

-- 3. Set channel-specific pricing (optional)
INSERT INTO channel_pricing (variant_id, channel_id, channel_price)
SELECT pv.id, 11, pp.base_price * 1.05  -- 5% markup
FROM product_variants pv
JOIN product_pricing pp ON pv.id = pp.variant_id
WHERE pp.currency_id = 9;  -- MXN
```

### Use Case 2: Launching in a New Region

**Scenario**: Expand to Australia

```sql
-- 1. Verify region exists (or create it)
INSERT INTO regions (region_code, region_name, country_code, timezone)
VALUES ('AU-EAST', 'Australia - East', 'AUS', 'Australia/Sydney');

-- 2. Add currency if needed
INSERT INTO currencies (currency_code, currency_name, symbol, exchange_rate_to_base)
VALUES ('AUD', 'Australian Dollar', 'A$', 1.53);

-- 3. Create location
INSERT INTO locations
(store_id, region_id, location_name, location_code, location_type, city, country_code, is_active, fulfills_online_orders)
VALUES
(1, 9, 'Sydney Fulfillment Center', 'SYD-FC-01', 'FULFILLMENT_CENTER', 'Sydney', 'AUS', TRUE, TRUE);

-- 4. Create online store channel
INSERT INTO store_channels
(store_id, channel_type_id, channel_name, channel_code, region_id, currency_id, language_id, channel_url)
VALUES
(1, 1, 'Australia Online Store', 'AU-ONLINE', 9, 10, 1, 'https://au.globalfashionhub.com');

-- 5. Set regional pricing
INSERT INTO regional_pricing (variant_id, region_id, currency_id, regional_price)
SELECT pv.id, 9, 10, pp.base_price * 1.53  -- USD to AUD conversion
FROM product_variants pv
JOIN product_pricing pp ON pv.id = pp.variant_id
WHERE pp.currency_id = 1;  -- Base USD pricing

-- 6. Allocate inventory
INSERT INTO inventory_items (variant_id, location_id, quantity_available, reorder_point, reorder_quantity)
SELECT pv.id, 9, 100, 20, 100
FROM product_variants pv
WHERE pv.is_active = TRUE;
```

### Use Case 3: Processing an Order

**Scenario**: Customer orders from US Online Store

```sql
-- 1. Create order
INSERT INTO orders
(store_id, channel_id, customer_id, order_code, order_status, financial_status,
 currency_id, subtotal, total_tax, total_shipping, total_price, shipping_address_id)
VALUES
(1, 1, 1, 'ORD-12345', 'PENDING', 'PENDING', 1, 119.98, 10.80, 5.99, 136.77, 1);

-- 2. Add line items
INSERT INTO order_line_items
(order_id, variant_id, product_name, variant_name, sku, quantity, unit_price, total_price, requires_shipping)
VALUES
(1, 1, 'Classic Cotton T-Shirt', 'Small / White', 'TSHIRT-CLASSIC-001-SM-WHT', 2, 29.99, 59.98, TRUE),
(1, 5, 'Designer Denim Jeans', '30 / Blue', 'JEANS-DENIM-001-30-BLU', 1, 89.99, 89.99, TRUE);

-- 3. Process payment
INSERT INTO order_transactions
(order_id, payment_method_id, transaction_type, amount, currency_id, gateway, status, processed_at)
VALUES
(1, 1, 'SALE', 136.77, 1, 'stripe', 'SUCCESS', CURRENT_TIMESTAMP);

-- 4. Update order status
UPDATE orders
SET order_status = 'PAID', financial_status = 'PAID'
WHERE id = 1;

-- 5. Commit inventory (from highest priority location)
UPDATE inventory_items ii
SET quantity_committed = quantity_committed + oli.quantity
FROM order_line_items oli
JOIN channel_locations cl ON oli.order_id IN (SELECT id FROM orders WHERE channel_id = cl.channel_id)
WHERE ii.variant_id = oli.variant_id
  AND ii.location_id = cl.location_id
  AND oli.order_id = 1
  AND cl.priority = 1;

-- 6. Create fulfillment
INSERT INTO order_fulfillments
(order_id, location_id, fulfillment_status)
VALUES (1, 1, 'PENDING');  -- NJ Fulfillment Center

-- 7. Add fulfillment items
INSERT INTO order_fulfillment_items (fulfillment_id, line_item_id, quantity)
SELECT 1, oli.id, oli.quantity
FROM order_line_items oli
WHERE oli.order_id = 1;

-- 8. Track order status
INSERT INTO order_tracking (order_id, status, created_by_user_id)
VALUES
(1, 'ORDER_PLACED', 1),
(1, 'PAYMENT_RECEIVED', 1);
```

## Sample Queries

### Query 1: Global Inventory Report

```sql
-- View all inventory across locations with product details
SELECT
    p.product_name,
    pv.variant_name,
    pv.sku,
    l.location_name,
    r.region_name,
    ii.quantity_available,
    ii.quantity_committed,
    (ii.quantity_available - ii.quantity_committed) as available_to_sell,
    ii.quantity_incoming
FROM inventory_items ii
JOIN product_variants pv ON ii.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN locations l ON ii.location_id = l.id
JOIN regions r ON l.region_id = r.id
WHERE ii.quantity_available > 0
ORDER BY p.product_name, l.location_name;
```

### Query 2: Channel Performance Dashboard

```sql
-- Sales by channel for the last 30 days
SELECT
    sc.channel_name,
    ct.type_name as channel_type,
    r.region_name,
    COUNT(o.id) as order_count,
    SUM(o.total_price) as total_revenue,
    c.currency_code,
    AVG(o.total_price) as average_order_value
FROM orders o
JOIN store_channels sc ON o.channel_id = sc.id
JOIN channel_types ct ON sc.channel_type_id = ct.id
JOIN regions r ON sc.region_id = r.id
JOIN currencies c ON sc.currency_id = c.id
WHERE o.created_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY sc.channel_name, ct.type_name, r.region_name, c.currency_code
ORDER BY total_revenue DESC;
```

### Query 3: Product Pricing Across All Markets

```sql
-- Show all pricing variations for a product
SELECT
    p.product_name,
    pv.variant_name,
    'Base Price' as price_type,
    NULL as region_channel,
    c.currency_code,
    pp.base_price as price,
    pp.compare_at_price
FROM product_pricing pp
JOIN product_variants pv ON pp.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN currencies c ON pp.currency_id = c.id
WHERE p.product_code = 'TSHIRT-CLASSIC-001'

UNION ALL

SELECT
    p.product_name,
    pv.variant_name,
    'Regional Price' as price_type,
    r.region_name as region_channel,
    c.currency_code,
    rp.regional_price as price,
    rp.compare_at_price
FROM regional_pricing rp
JOIN product_variants pv ON rp.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN regions r ON rp.region_id = r.id
JOIN currencies c ON rp.currency_id = c.id
WHERE p.product_code = 'TSHIRT-CLASSIC-001'

UNION ALL

SELECT
    p.product_name,
    pv.variant_name,
    'Channel Price' as price_type,
    sc.channel_name as region_channel,
    c.currency_code,
    cp.channel_price as price,
    cp.compare_at_price
FROM channel_pricing cp
JOIN product_variants pv ON cp.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN store_channels sc ON cp.channel_id = sc.id
JOIN currencies c ON sc.currency_id = c.id
WHERE p.product_code = 'TSHIRT-CLASSIC-001'

ORDER BY product_name, variant_name, price_type;
```

### Query 4: Low Stock Alert by Location

```sql
-- Products below reorder point
SELECT
    l.location_name,
    r.region_name,
    p.product_name,
    pv.variant_name,
    pv.sku,
    ii.quantity_available,
    ii.reorder_point,
    ii.reorder_quantity,
    (ii.reorder_point - ii.quantity_available) as units_below_threshold
FROM inventory_items ii
JOIN product_variants pv ON ii.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN locations l ON ii.location_id = l.id
JOIN regions r ON l.region_id = r.id
WHERE ii.quantity_available <= ii.reorder_point
  AND l.is_active = TRUE
ORDER BY units_below_threshold DESC;
```

### Query 5: Customer Lifetime Value

```sql
-- Top customers by total spend
SELECT
    c.id,
    c.first_name,
    c.last_name,
    cu.email,
    COUNT(o.id) as order_count,
    SUM(o.total_price) as lifetime_value,
    MAX(o.created_at) as last_order_date,
    CASE
        WHEN cm.membership_tier_id IS NOT NULL THEN mt.tier_name
        ELSE 'No Membership'
    END as membership_status
FROM customers c
JOIN users cu ON c.user_id = cu.id
LEFT JOIN orders o ON c.id = o.customer_id
LEFT JOIN customer_memberships cm ON c.id = cm.customer_id AND cm.status = 'ACTIVE'
LEFT JOIN membership_tiers mt ON cm.membership_tier_id = mt.id
WHERE o.financial_status = 'PAID'
GROUP BY c.id, c.first_name, c.last_name, cu.email, cm.membership_tier_id, mt.tier_name
ORDER BY lifetime_value DESC
LIMIT 20;
```

## Files in This Repository

- **schema.sql** - Complete database schema with all 56 tables
- **init-data.sql** - Sample data initialization
- **docker-compose.yml** - Docker configuration
- **DEPLOYMENT.md** - Detailed deployment and connection guide
- **.env.example** - Environment variables template

## Next Steps

1. **Explore the Data**: Connect with DBeaver and browse the sample data
2. **Run Sample Queries**: Try the queries in this README
3. **Understand Relationships**: Use DBeaver's ER diagram tool to visualize table relationships
4. **Customize**: Modify the schema to fit your specific needs
5. **Build Your Application**: Use this as the foundation for your e-commerce platform

## Technical Specifications

- **Database**: PostgreSQL 16
- **Total Tables**: 56
- **Indexes**: 30+ for performance
- **Sample Data**: 10+ entities across all major tables
- **Docker Support**: Fully containerized
- **Container Port**: 5434 (PostgreSQL)
- **pgAdmin Port**: 5050 (Web UI)

## Architecture Highlights

This system demonstrates:
- ✅ Multi-tenancy support (multiple stores)
- ✅ Horizontal scalability (region-based partitioning possible)
- ✅ Inventory accuracy (committed vs available tracking)
- ✅ Complex pricing hierarchies (3-tier system)
- ✅ Audit trails (login audits, order tracking)
- ✅ International commerce (currencies, languages, regions)
- ✅ Marketplace integration (channel architecture)
- ✅ Return/refund workflows
- ✅ Loyalty and membership programs
- ✅ Analytics foundations

## License

This database schema is provided as-is for educational and commercial use.

## Support

For questions or issues:
- Review the DEPLOYMENT.md for setup help
- Check sample queries in this README
- Examine schema.sql for table definitions
- Explore init-data.sql for data examples

---

**Built with inspiration from Shopify's world-class e-commerce architecture** 🛍️
