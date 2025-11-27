# E-Commerce Database Deployment Guide

## Quick Start

### Prerequisites
- Docker Desktop installed and running
- DBeaver (or any PostgreSQL client) installed
- At least 2GB of free RAM

### Step 1: Start the Database

```bash
# Navigate to the project directory
cd /Users/coro/Desktop/Github/ecommerce-database

# Start PostgreSQL and pgAdmin containers
docker-compose up -d

# Verify containers are running
docker-compose ps
```

You should see two containers running:
- `ecommerce-postgres` (PostgreSQL database)
- `ecommerce-pgadmin` (Web-based database management)

### Step 2: Connect with DBeaver

#### Connection Details:
- **Host:** `localhost`
- **Port:** `5434`
- **Database:** `ecommerce_db`
- **Username:** `ecommerce_admin`
- **Password:** `ecommerce_secure_password_2024`

#### Steps in DBeaver:
1. Click "New Database Connection" (plug icon)
2. Select "PostgreSQL"
3. Enter the connection details above
4. Click "Test Connection" to verify
5. Click "Finish"

### Step 3: Explore the Database

Once connected, you'll see all 60+ tables organized by their purpose:
- User management
- Store and channel architecture
- Regional inventory
- Product catalog
- Orders and fulfillment
- Payments and shipping
- Returns and discounts

## Alternative Access Methods

### Using pgAdmin (Web Interface)

1. Open browser and go to: `http://localhost:5050`
2. Login with:
   - **Email:** `admin@ecommerce.local`
   - **Password:** `admin123`
3. Right-click "Servers" → "Register" → "Server"
4. General tab: Name = "E-Commerce DB"
5. Connection tab:
   - Host: `postgres` (container name)
   - Port: `5432`
   - Database: `ecommerce_db`
   - Username: `ecommerce_admin`
   - Password: `ecommerce_secure_password_2024`

### Using psql (Command Line)

```bash
# Connect directly to the database
docker exec -it ecommerce-postgres psql -U ecommerce_admin -d ecommerce_db

# Run queries
SELECT * FROM stores;
SELECT * FROM store_channels;
\dt  # List all tables
\q   # Quit
```

## Stopping and Restarting

```bash
# Stop containers (data persists)
docker-compose down

# Start containers again
docker-compose up -d

# Stop and remove all data (fresh start)
docker-compose down -v
```

## Troubleshooting

### Port 5432 already in use
If you have PostgreSQL running locally:
```bash
# Option 1: Stop local PostgreSQL
brew services stop postgresql  # macOS
sudo systemctl stop postgresql  # Linux

# Option 2: Already using port 5434
# This project is configured to use port 5434 to avoid conflicts
# Connect to localhost:5434 in DBeaver
```

### Containers won't start
```bash
# Check Docker is running
docker ps

# View logs
docker-compose logs postgres
docker-compose logs pgadmin

# Restart Docker Desktop and try again
```

### Database connection refused
```bash
# Wait for database to fully initialize (15-30 seconds on first run)
docker-compose logs -f postgres

# Look for: "database system is ready to accept connections"
```

## Data Persistence

All database data is stored in Docker volumes:
- `postgres_data` - Database files
- `pgadmin_data` - pgAdmin configuration

Data persists between container restarts. To completely reset:
```bash
docker-compose down -v  # WARNING: Deletes all data
docker-compose up -d    # Fresh initialization
```

## Sample Queries to Get Started

```sql
-- View all stores
SELECT * FROM stores;

-- View all sales channels for a store
SELECT sc.*, ct.type_name, r.region_name, c.currency_code
FROM store_channels sc
JOIN channel_types ct ON sc.channel_type_id = ct.id
JOIN regions r ON sc.region_id = r.id
JOIN currencies c ON sc.currency_id = c.id
WHERE sc.store_id = 1;

-- View inventory across all locations
SELECT
    p.product_name,
    pv.variant_name,
    l.location_name,
    r.region_name,
    ii.quantity_available,
    ii.quantity_committed
FROM inventory_items ii
JOIN product_variants pv ON ii.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN locations l ON ii.location_id = l.id
JOIN regions r ON l.region_id = r.id
ORDER BY p.product_name, l.location_name;

-- View regional pricing
SELECT
    p.product_name,
    pv.variant_name,
    r.region_name,
    c.currency_code,
    rp.regional_price,
    rp.compare_at_price
FROM regional_pricing rp
JOIN product_variants pv ON rp.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN regions r ON rp.region_id = r.id
JOIN currencies c ON rp.currency_id = c.id
ORDER BY p.product_name, r.region_name;
```

## Next Steps

1. Explore the schema in `schema.sql`
2. Review sample data in `init-data.sql`
3. Read the architecture documentation in `README.md`
4. Start building your application!

## Support

For issues or questions:
- Check the main README.md for architecture details
- Review the schema.sql for table definitions
- Consult DBeaver's documentation for client usage
