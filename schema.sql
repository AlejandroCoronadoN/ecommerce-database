-- ============================================================================
-- MULTI-REGION, MULTI-CHANNEL E-COMMERCE DATABASE SCHEMA
-- Inspired by Shopify Architecture
-- ============================================================================

-- ============================================================================
-- 1. CORE USER MANAGEMENT
-- ============================================================================

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255),
    phone VARCHAR(50),
    user_type VARCHAR(20) NOT NULL CHECK (user_type IN ('INTERNAL', 'EXTERNAL')),
    status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE user_roles (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    role_id INTEGER REFERENCES roles(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, role_id)
);

CREATE TABLE internal_user_login_audit (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    logout_time TIMESTAMP,
    ip_address INET,
    action_performed TEXT,
    session_id VARCHAR(255)
);

CREATE TABLE external_user_login_audit (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    logout_time TIMESTAMP,
    ip_address INET,
    device_info TEXT,
    session_id VARCHAR(255)
);

-- ============================================================================
-- 2. STORE & CHANNEL ARCHITECTURE (Shopify-inspired)
-- ============================================================================

CREATE TABLE regions (
    id SERIAL PRIMARY KEY,
    region_code VARCHAR(10) UNIQUE NOT NULL,
    region_name VARCHAR(100) NOT NULL,
    country_code VARCHAR(3),
    timezone VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE currencies (
    id SERIAL PRIMARY KEY,
    currency_code VARCHAR(3) UNIQUE NOT NULL,
    currency_name VARCHAR(50),
    symbol VARCHAR(10),
    exchange_rate_to_base DECIMAL(15, 6) DEFAULT 1.0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE languages (
    id SERIAL PRIMARY KEY,
    language_code VARCHAR(10) UNIQUE NOT NULL,
    language_name VARCHAR(50),
    is_rtl BOOLEAN DEFAULT FALSE
);

-- Core Store entity (represents a business/merchant)
CREATE TABLE stores (
    id BIGSERIAL PRIMARY KEY,
    store_name VARCHAR(255) NOT NULL,
    store_code VARCHAR(50) UNIQUE NOT NULL,
    owner_user_id BIGINT REFERENCES users(id),
    primary_region_id INTEGER REFERENCES regions(id),
    primary_currency_id INTEGER REFERENCES currencies(id),
    primary_language_id INTEGER REFERENCES languages(id),
    status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED')),
    store_email VARCHAR(255),
    store_phone VARCHAR(50),
    tax_id VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Channel Types: Online Store, POS, Mobile App, Social Media, Marketplace
CREATE TABLE channel_types (
    id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Store Channels - A store can have multiple sales channels
CREATE TABLE store_channels (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    channel_type_id INTEGER REFERENCES channel_types(id),
    channel_name VARCHAR(255) NOT NULL,
    channel_code VARCHAR(50) NOT NULL,
    region_id INTEGER REFERENCES regions(id),
    currency_id INTEGER REFERENCES currencies(id),
    language_id INTEGER REFERENCES languages(id),
    status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    channel_url VARCHAR(500),
    configuration JSONB, -- Store channel-specific settings
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(store_id, channel_code)
);

-- Store Regions - Maps stores to regions they operate in
CREATE TABLE store_regions (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    region_id INTEGER REFERENCES regions(id),
    is_primary BOOLEAN DEFAULT FALSE,
    ships_to BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(store_id, region_id)
);

-- ============================================================================
-- 3. LOCATION & INVENTORY MANAGEMENT
-- ============================================================================

CREATE TABLE locations (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    region_id INTEGER REFERENCES regions(id),
    location_name VARCHAR(255) NOT NULL,
    location_code VARCHAR(50) NOT NULL,
    location_type VARCHAR(50) CHECK (location_type IN ('WAREHOUSE', 'RETAIL', 'DROPSHIP', 'FULFILLMENT_CENTER')),
    address_line1 VARCHAR(255),
    address_line2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country_code VARCHAR(3),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    is_active BOOLEAN DEFAULT TRUE,
    fulfills_online_orders BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(store_id, location_code)
);

-- Link channels to locations for inventory fulfillment
CREATE TABLE channel_locations (
    id BIGSERIAL PRIMARY KEY,
    channel_id BIGINT REFERENCES store_channels(id) ON DELETE CASCADE,
    location_id BIGINT REFERENCES locations(id) ON DELETE CASCADE,
    priority INTEGER DEFAULT 1, -- Fulfillment priority
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(channel_id, location_id)
);

-- ============================================================================
-- 4. PRODUCT CATALOG
-- ============================================================================

CREATE TABLE product_categories (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    category_name VARCHAR(255) NOT NULL,
    parent_category_id BIGINT REFERENCES product_categories(id),
    description TEXT,
    image_path VARCHAR(500),
    sort_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    product_name VARCHAR(255) NOT NULL,
    product_code VARCHAR(100) NOT NULL,
    category_id BIGINT REFERENCES product_categories(id),
    description TEXT,
    unit VARCHAR(50), -- kg, gms, piece, packet, liter
    status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE', 'ARCHIVED')),
    track_inventory BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(store_id, product_code)
);

CREATE TABLE product_images (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    image_path VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE product_variants (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    variant_name VARCHAR(255),
    sku VARCHAR(100) UNIQUE NOT NULL,
    barcode VARCHAR(100),
    weight DECIMAL(10, 3),
    weight_unit VARCHAR(10), -- kg, g, lb, oz
    requires_shipping BOOLEAN DEFAULT TRUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Variant options (e.g., Size: Small, Medium, Large / Color: Red, Blue)
CREATE TABLE product_options (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    option_name VARCHAR(100) NOT NULL, -- Size, Color, Material
    option_value VARCHAR(100) NOT NULL, -- Small, Red, Cotton
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE variant_options (
    id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
    option_id BIGINT REFERENCES product_options(id) ON DELETE CASCADE,
    UNIQUE(variant_id, option_id)
);

CREATE TABLE product_attributes (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    attribute_key VARCHAR(100) NOT NULL,
    attribute_value TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 5. REGIONAL PRICING
-- ============================================================================

-- Base pricing per variant
CREATE TABLE product_pricing (
    id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
    currency_id INTEGER REFERENCES currencies(id),
    base_price DECIMAL(15, 2) NOT NULL,
    compare_at_price DECIMAL(15, 2), -- Original price for showing discounts
    cost_per_item DECIMAL(15, 2), -- For profit calculation
    status VARCHAR(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(variant_id, currency_id)
);

-- Regional pricing overrides
CREATE TABLE regional_pricing (
    id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
    region_id INTEGER REFERENCES regions(id),
    currency_id INTEGER REFERENCES currencies(id),
    regional_price DECIMAL(15, 2) NOT NULL,
    compare_at_price DECIMAL(15, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(variant_id, region_id, currency_id)
);

-- Channel-specific pricing
CREATE TABLE channel_pricing (
    id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
    channel_id BIGINT REFERENCES store_channels(id) ON DELETE CASCADE,
    channel_price DECIMAL(15, 2) NOT NULL,
    compare_at_price DECIMAL(15, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(variant_id, channel_id)
);

-- ============================================================================
-- 6. INVENTORY MANAGEMENT (Location-based)
-- ============================================================================

CREATE TABLE inventory_items (
    id BIGSERIAL PRIMARY KEY,
    variant_id BIGINT REFERENCES product_variants(id) ON DELETE CASCADE,
    location_id BIGINT REFERENCES locations(id) ON DELETE CASCADE,
    quantity_available INTEGER DEFAULT 0,
    quantity_committed INTEGER DEFAULT 0, -- Reserved for orders
    quantity_incoming INTEGER DEFAULT 0, -- Expected from suppliers
    quantity_damaged INTEGER DEFAULT 0,
    reorder_point INTEGER DEFAULT 0,
    reorder_quantity INTEGER DEFAULT 0,
    last_stock_check TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(variant_id, location_id)
);

CREATE TABLE inventory_transfers (
    id BIGSERIAL PRIMARY KEY,
    from_location_id BIGINT REFERENCES locations(id),
    to_location_id BIGINT REFERENCES locations(id),
    transfer_status VARCHAR(50) CHECK (transfer_status IN ('PENDING', 'IN_TRANSIT', 'COMPLETED', 'CANCELLED')),
    initiated_by_user_id BIGINT REFERENCES users(id),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP
);

CREATE TABLE inventory_transfer_items (
    id BIGSERIAL PRIMARY KEY,
    transfer_id BIGINT REFERENCES inventory_transfers(id) ON DELETE CASCADE,
    variant_id BIGINT REFERENCES product_variants(id),
    quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE inventory_adjustments (
    id BIGSERIAL PRIMARY KEY,
    inventory_item_id BIGINT REFERENCES inventory_items(id) ON DELETE CASCADE,
    adjustment_type VARCHAR(50) CHECK (adjustment_type IN ('RECOUNT', 'DAMAGE', 'LOSS', 'RECEIVED', 'CORRECTION')),
    quantity_change INTEGER NOT NULL,
    reason TEXT,
    adjusted_by_user_id BIGINT REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 7. CUSTOMER MANAGEMENT
-- ============================================================================

CREATE TABLE customers (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    company VARCHAR(255),
    preferred_language_id INTEGER REFERENCES languages(id),
    preferred_currency_id INTEGER REFERENCES currencies(id),
    marketing_opt_in BOOLEAN DEFAULT FALSE,
    tax_exempt BOOLEAN DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customer_addresses (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(id) ON DELETE CASCADE,
    address_type VARCHAR(20) CHECK (address_type IN ('BILLING', 'SHIPPING', 'BOTH')),
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    company VARCHAR(255),
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(20) NOT NULL,
    country_code VARCHAR(3) NOT NULL,
    phone VARCHAR(50),
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 8. ORDER MANAGEMENT
-- ============================================================================

CREATE TABLE orders (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    channel_id BIGINT REFERENCES store_channels(id),
    customer_id BIGINT REFERENCES customers(id),
    order_code VARCHAR(100) UNIQUE NOT NULL,
    order_number INTEGER, -- Human-readable sequential number per store
    order_status VARCHAR(50) DEFAULT 'PENDING' CHECK (order_status IN
        ('PENDING', 'PAYMENT_PENDING', 'PAID', 'PROCESSING', 'FULFILLED', 'SHIPPED', 'DELIVERED', 'CANCELLED', 'REFUNDED')),
    financial_status VARCHAR(50) DEFAULT 'PENDING' CHECK (financial_status IN
        ('PENDING', 'AUTHORIZED', 'PAID', 'PARTIALLY_PAID', 'REFUNDED', 'PARTIALLY_REFUNDED', 'VOIDED')),
    fulfillment_status VARCHAR(50) CHECK (fulfillment_status IN
        ('UNFULFILLED', 'PARTIALLY_FULFILLED', 'FULFILLED', 'RESTOCKED')),
    currency_id INTEGER REFERENCES currencies(id),
    subtotal DECIMAL(15, 2) NOT NULL,
    total_tax DECIMAL(15, 2) DEFAULT 0,
    total_shipping DECIMAL(15, 2) DEFAULT 0,
    total_discounts DECIMAL(15, 2) DEFAULT 0,
    total_price DECIMAL(15, 2) NOT NULL,
    billing_address_id BIGINT REFERENCES customer_addresses(id),
    shipping_address_id BIGINT REFERENCES customer_addresses(id),
    customer_notes TEXT,
    internal_notes TEXT,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cancelled_at TIMESTAMP,
    cancelled_reason TEXT
);

CREATE TABLE order_line_items (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    variant_id BIGINT REFERENCES product_variants(id),
    product_name VARCHAR(255) NOT NULL, -- Snapshot at order time
    variant_name VARCHAR(255),
    sku VARCHAR(100),
    quantity INTEGER NOT NULL,
    quantity_fulfilled INTEGER DEFAULT 0,
    unit_price DECIMAL(15, 2) NOT NULL,
    total_price DECIMAL(15, 2) NOT NULL,
    total_discount DECIMAL(15, 2) DEFAULT 0,
    total_tax DECIMAL(15, 2) DEFAULT 0,
    requires_shipping BOOLEAN DEFAULT TRUE,
    line_item_status VARCHAR(50) DEFAULT 'UNFULFILLED' CHECK (line_item_status IN
        ('UNFULFILLED', 'FULFILLED', 'PARTIALLY_FULFILLED', 'REFUNDED')),
    fulfillment_location_id BIGINT REFERENCES locations(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_fulfillments (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    location_id BIGINT REFERENCES locations(id),
    fulfillment_status VARCHAR(50) DEFAULT 'PENDING' CHECK (fulfillment_status IN
        ('PENDING', 'IN_PROGRESS', 'SUCCESS', 'CANCELLED', 'ERROR')),
    tracking_number VARCHAR(255),
    tracking_url VARCHAR(500),
    carrier VARCHAR(100),
    shipped_at TIMESTAMP,
    delivered_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_fulfillment_items (
    id BIGSERIAL PRIMARY KEY,
    fulfillment_id BIGINT REFERENCES order_fulfillments(id) ON DELETE CASCADE,
    line_item_id BIGINT REFERENCES order_line_items(id),
    quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 9. PAYMENT PROCESSING
-- ============================================================================

CREATE TABLE payment_methods (
    id SERIAL PRIMARY KEY,
    method_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payment_method_parameters (
    id BIGSERIAL PRIMARY KEY,
    payment_method_id INTEGER REFERENCES payment_methods(id) ON DELETE CASCADE,
    parameter_key VARCHAR(100) NOT NULL,
    parameter_value TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_transactions (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    payment_method_id INTEGER REFERENCES payment_methods(id),
    transaction_type VARCHAR(50) CHECK (transaction_type IN
        ('AUTHORIZATION', 'CAPTURE', 'SALE', 'REFUND', 'VOID')),
    amount DECIMAL(15, 2) NOT NULL,
    currency_id INTEGER REFERENCES currencies(id),
    gateway VARCHAR(100),
    gateway_transaction_id VARCHAR(255),
    status VARCHAR(50) CHECK (status IN
        ('PENDING', 'SUCCESS', 'FAILURE', 'ERROR')),
    error_code VARCHAR(50),
    error_message TEXT,
    processed_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 10. SHIPPING & LOGISTICS
-- ============================================================================

CREATE TABLE shipping_zones (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    zone_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE shipping_zone_regions (
    id BIGSERIAL PRIMARY KEY,
    zone_id BIGINT REFERENCES shipping_zones(id) ON DELETE CASCADE,
    region_id INTEGER REFERENCES regions(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(zone_id, region_id)
);

CREATE TABLE shipping_rates (
    id BIGSERIAL PRIMARY KEY,
    zone_id BIGINT REFERENCES shipping_zones(id) ON DELETE CASCADE,
    rate_name VARCHAR(255) NOT NULL,
    rate_type VARCHAR(50) CHECK (rate_type IN ('FLAT', 'WEIGHT_BASED', 'PRICE_BASED')),
    price DECIMAL(15, 2) NOT NULL,
    currency_id INTEGER REFERENCES currencies(id),
    min_weight DECIMAL(10, 3),
    max_weight DECIMAL(10, 3),
    min_price DECIMAL(15, 2),
    max_price DECIMAL(15, 2),
    estimated_days_min INTEGER,
    estimated_days_max INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_shipping_lines (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    shipping_rate_id BIGINT REFERENCES shipping_rates(id),
    title VARCHAR(255) NOT NULL,
    price DECIMAL(15, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_tracking (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    status VARCHAR(100) NOT NULL,
    notes TEXT,
    created_by_user_id BIGINT REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 11. RETURNS & REFUNDS
-- ============================================================================

CREATE TABLE order_returns (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    customer_id BIGINT REFERENCES customers(id),
    return_code VARCHAR(100) UNIQUE NOT NULL,
    return_status VARCHAR(50) DEFAULT 'REQUESTED' CHECK (return_status IN
        ('REQUESTED', 'APPROVED', 'REJECTED', 'RECEIVED', 'PROCESSING', 'COMPLETED', 'CANCELLED')),
    reason TEXT,
    customer_notes TEXT,
    internal_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE order_return_items (
    id BIGSERIAL PRIMARY KEY,
    return_id BIGINT REFERENCES order_returns(id) ON DELETE CASCADE,
    line_item_id BIGINT REFERENCES order_line_items(id),
    quantity INTEGER NOT NULL,
    return_reason VARCHAR(100),
    condition VARCHAR(50) CHECK (condition IN ('UNOPENED', 'OPENED', 'DAMAGED', 'DEFECTIVE')),
    action_requested VARCHAR(50) CHECK (action_requested IN ('REFUND', 'REPLACEMENT', 'STORE_CREDIT')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE return_approvals (
    id BIGSERIAL PRIMARY KEY,
    return_id BIGINT REFERENCES order_returns(id) ON DELETE CASCADE,
    approved_by_user_id BIGINT REFERENCES users(id),
    approval_status VARCHAR(50) CHECK (approval_status IN ('APPROVED', 'REJECTED')),
    refund_amount DECIMAL(15, 2),
    restocking_fee DECIMAL(15, 2) DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 12. DISCOUNTS & PROMOTIONS
-- ============================================================================

CREATE TABLE discount_types (
    id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT
);

CREATE TABLE discounts (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    discount_type_id INTEGER REFERENCES discount_types(id),
    discount_code VARCHAR(100),
    discount_name VARCHAR(255) NOT NULL,
    value DECIMAL(15, 2) NOT NULL,
    value_type VARCHAR(20) CHECK (value_type IN ('PERCENTAGE', 'FIXED_AMOUNT')),
    applies_to VARCHAR(50) CHECK (applies_to IN ('ORDER', 'PRODUCT', 'COLLECTION', 'SHIPPING')),
    minimum_purchase_amount DECIMAL(15, 2),
    usage_limit INTEGER,
    usage_count INTEGER DEFAULT 0,
    valid_from TIMESTAMP,
    valid_until TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(store_id, discount_code)
);

CREATE TABLE discount_products (
    id BIGSERIAL PRIMARY KEY,
    discount_id BIGINT REFERENCES discounts(id) ON DELETE CASCADE,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(discount_id, product_id)
);

CREATE TABLE discount_channels (
    id BIGSERIAL PRIMARY KEY,
    discount_id BIGINT REFERENCES discounts(id) ON DELETE CASCADE,
    channel_id BIGINT REFERENCES store_channels(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(discount_id, channel_id)
);

CREATE TABLE order_discounts (
    id BIGSERIAL PRIMARY KEY,
    order_id BIGINT REFERENCES orders(id) ON DELETE CASCADE,
    discount_id BIGINT REFERENCES discounts(id),
    discount_code VARCHAR(100),
    discount_amount DECIMAL(15, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 13. MEMBERSHIP & LOYALTY
-- ============================================================================

CREATE TABLE membership_tiers (
    id BIGSERIAL PRIMARY KEY,
    store_id BIGINT REFERENCES stores(id) ON DELETE CASCADE,
    tier_name VARCHAR(100) NOT NULL,
    tier_level INTEGER NOT NULL,
    duration_months INTEGER,
    membership_fee DECIMAL(15, 2) DEFAULT 0,
    discount_value DECIMAL(15, 2) NOT NULL,
    discount_type VARCHAR(20) CHECK (discount_type IN ('PERCENTAGE', 'FIXED_AMOUNT')),
    benefits TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customer_memberships (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(id) ON DELETE CASCADE,
    membership_tier_id BIGINT REFERENCES membership_tiers(id),
    status VARCHAR(50) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'EXPIRED', 'CANCELLED', 'SUSPENDED')),
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE loyalty_points (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(id) ON DELETE CASCADE,
    points_balance INTEGER DEFAULT 0,
    lifetime_points INTEGER DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE loyalty_transactions (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT REFERENCES customers(id) ON DELETE CASCADE,
    order_id BIGINT REFERENCES orders(id),
    transaction_type VARCHAR(50) CHECK (transaction_type IN ('EARNED', 'REDEEMED', 'EXPIRED', 'ADJUSTED')),
    points_change INTEGER NOT NULL,
    reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 14. ANALYTICS & REPORTING
-- ============================================================================

CREATE TABLE channel_analytics (
    id BIGSERIAL PRIMARY KEY,
    channel_id BIGINT REFERENCES store_channels(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    sessions INTEGER DEFAULT 0,
    visitors INTEGER DEFAULT 0,
    orders_count INTEGER DEFAULT 0,
    total_sales DECIMAL(15, 2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(channel_id, date)
);

CREATE TABLE product_analytics (
    id BIGSERIAL PRIMARY KEY,
    product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
    channel_id BIGINT REFERENCES store_channels(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    views INTEGER DEFAULT 0,
    add_to_cart INTEGER DEFAULT 0,
    purchases INTEGER DEFAULT 0,
    revenue DECIMAL(15, 2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(product_id, channel_id, date)
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- User indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_user_type ON users(user_type);

-- Store and channel indexes
CREATE INDEX idx_stores_store_code ON stores(store_code);
CREATE INDEX idx_store_channels_store_id ON store_channels(store_id);
CREATE INDEX idx_store_channels_status ON store_channels(status);

-- Product indexes
CREATE INDEX idx_products_store_id ON products(store_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_product_variants_product_id ON product_variants(product_id);
CREATE INDEX idx_product_variants_sku ON product_variants(sku);

-- Inventory indexes
CREATE INDEX idx_inventory_items_variant_id ON inventory_items(variant_id);
CREATE INDEX idx_inventory_items_location_id ON inventory_items(location_id);

-- Order indexes
CREATE INDEX idx_orders_store_id ON orders(store_id);
CREATE INDEX idx_orders_channel_id ON orders(channel_id);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_order_code ON orders(order_code);
CREATE INDEX idx_orders_order_status ON orders(order_status);
CREATE INDEX idx_orders_created_at ON orders(created_at);
CREATE INDEX idx_order_line_items_order_id ON order_line_items(order_id);
CREATE INDEX idx_order_line_items_variant_id ON order_line_items(variant_id);

-- Customer indexes
CREATE INDEX idx_customers_user_id ON customers(user_id);
CREATE INDEX idx_customers_store_id ON customers(store_id);
CREATE INDEX idx_customer_addresses_customer_id ON customer_addresses(customer_id);

-- Location indexes
CREATE INDEX idx_locations_store_id ON locations(store_id);
CREATE INDEX idx_locations_region_id ON locations(region_id);

-- Pricing indexes
CREATE INDEX idx_product_pricing_variant_id ON product_pricing(variant_id);
CREATE INDEX idx_regional_pricing_variant_id ON regional_pricing(variant_id);
CREATE INDEX idx_regional_pricing_region_id ON regional_pricing(region_id);
CREATE INDEX idx_channel_pricing_variant_id ON channel_pricing(variant_id);
CREATE INDEX idx_channel_pricing_channel_id ON channel_pricing(channel_id);

-- ============================================================================
-- INITIAL REFERENCE DATA
-- ============================================================================

-- Insert default roles
INSERT INTO roles (role_name, description) VALUES
    ('SUPER_ADMIN', 'Full system access'),
    ('STORE_OWNER', 'Store owner with full store access'),
    ('STORE_ADMIN', 'Store administrator'),
    ('OPERATIONS', 'Order fulfillment and operations'),
    ('INVENTORY_MANAGER', 'Inventory management'),
    ('CUSTOMER_SERVICE', 'Customer service representative'),
    ('CUSTOMER', 'Regular customer');

-- Insert channel types
INSERT INTO channel_types (type_name, description) VALUES
    ('ONLINE_STORE', 'Primary online storefront'),
    ('POS', 'Point of Sale - Physical retail location'),
    ('MOBILE_APP', 'Mobile application'),
    ('SOCIAL_MEDIA', 'Social media integration (Instagram, Facebook)'),
    ('MARKETPLACE', 'Third-party marketplace (Amazon, eBay)'),
    ('WHOLESALE', 'Wholesale B2B channel');

-- Insert payment methods
INSERT INTO payment_methods (method_name, description) VALUES
    ('CREDIT_CARD', 'Credit card payment'),
    ('DEBIT_CARD', 'Debit card payment'),
    ('PAYPAL', 'PayPal payment'),
    ('STRIPE', 'Stripe payment'),
    ('CASH', 'Cash payment'),
    ('BANK_TRANSFER', 'Bank transfer'),
    ('CRYPTO', 'Cryptocurrency payment'),
    ('STORE_CREDIT', 'Store credit');

-- Insert discount types
INSERT INTO discount_types (type_name, description) VALUES
    ('COUPON_CODE', 'Discount code entered at checkout'),
    ('AUTOMATIC', 'Automatically applied discount'),
    ('MEMBERSHIP', 'Member-only discount'),
    ('BULK', 'Volume/bulk purchase discount'),
    ('SEASONAL', 'Seasonal promotion');

-- Insert sample currencies
INSERT INTO currencies (currency_code, currency_name, symbol, exchange_rate_to_base) VALUES
    ('USD', 'US Dollar', '$', 1.00),
    ('EUR', 'Euro', '€', 0.92),
    ('GBP', 'British Pound', '£', 0.79),
    ('CAD', 'Canadian Dollar', 'C$', 1.36),
    ('AUD', 'Australian Dollar', 'A$', 1.53),
    ('JPY', 'Japanese Yen', '¥', 149.50),
    ('CNY', 'Chinese Yuan', '¥', 7.24),
    ('INR', 'Indian Rupee', '₹', 83.12),
    ('MXN', 'Mexican Peso', '$', 17.15);

-- Insert sample regions
INSERT INTO regions (region_code, region_name, country_code, timezone) VALUES
    ('US-EAST', 'United States - East Coast', 'USA', 'America/New_York'),
    ('US-WEST', 'United States - West Coast', 'USA', 'America/Los_Angeles'),
    ('US-CENTRAL', 'United States - Central', 'USA', 'America/Chicago'),
    ('CA-ON', 'Canada - Ontario', 'CAN', 'America/Toronto'),
    ('CA-BC', 'Canada - British Columbia', 'CAN', 'America/Vancouver'),
    ('UK', 'United Kingdom', 'GBR', 'Europe/London'),
    ('EU-WEST', 'Western Europe', 'EUR', 'Europe/Paris'),
    ('EU-CENTRAL', 'Central Europe', 'EUR', 'Europe/Berlin'),
    ('AU-EAST', 'Australia - East', 'AUS', 'Australia/Sydney'),
    ('JP', 'Japan', 'JPN', 'Asia/Tokyo'),
    ('CN', 'China', 'CHN', 'Asia/Shanghai'),
    ('IN', 'India', 'IND', 'Asia/Kolkata'),
    ('MX', 'Mexico', 'MEX', 'America/Mexico_City');

-- Insert languages
INSERT INTO languages (language_code, language_name, is_rtl) VALUES
    ('en', 'English', FALSE),
    ('es', 'Spanish', FALSE),
    ('fr', 'French', FALSE),
    ('de', 'German', FALSE),
    ('it', 'Italian', FALSE),
    ('pt', 'Portuguese', FALSE),
    ('ja', 'Japanese', FALSE),
    ('zh', 'Chinese', FALSE),
    ('hi', 'Hindi', FALSE),
    ('ar', 'Arabic', TRUE);
