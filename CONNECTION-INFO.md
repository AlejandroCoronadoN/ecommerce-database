# Quick Connection Guide

## DBeaver Connection

1. Open DBeaver
2. Click "New Database Connection" (plug icon)
3. Select **PostgreSQL**
4. Enter these details:

```
Host:     localhost
Port:     5434
Database: ecommerce_db
Username: ecommerce_admin
Password: ecommerce_secure_password_2024
```

5. Click "Test Connection"
6. Click "Finish"

## Database Overview

Once connected, you'll see **56 tables** organized into:

- **Store & Channel Architecture** (10 sales channels across 8 locations)
- **Regional Inventory** (divergent inventory per location)
- **Multi-Currency Pricing** (USD, GBP, EUR, MXN, etc.)
- **Product Catalog** (5 products, 13 variants)
- **Order Management** (with complex fulfillment)
- **Customer Management** (3 sample customers)
- **Returns, Discounts, Loyalty Programs**

## Quick Verification Queries

### See all stores and channels:
```sql
SELECT s.store_name, sc.channel_name, ct.type_name, r.region_name
FROM stores s
JOIN store_channels sc ON s.id = sc.store_id
JOIN channel_types ct ON sc.channel_type_id = ct.id
JOIN regions r ON sc.region_id = r.id;
```

### See inventory distribution:
```sql
SELECT
    p.product_name,
    pv.variant_name,
    l.location_name,
    r.region_name,
    ii.quantity_available
FROM inventory_items ii
JOIN product_variants pv ON ii.variant_id = pv.id
JOIN products p ON pv.product_id = p.id
JOIN locations l ON ii.location_id = l.id
JOIN regions r ON l.region_id = r.id
ORDER BY p.product_name, l.location_name;
```

## Container Management

```bash
# View running containers
docker ps

# Stop containers
docker-compose down

# Start containers
docker-compose up -d

# View logs
docker logs ecommerce-postgres

# Access database via CLI
docker exec -it ecommerce-postgres psql -U ecommerce_admin -d ecommerce_db
```

## Web Interface (pgAdmin)

If pgAdmin is running:
- URL: http://localhost:5050
- Email: admin@ecommerce.local
- Password: admin123

## Need Help?

- See [README.md](README.md) for architecture details
- See [DEPLOYMENT.md](DEPLOYMENT.md) for troubleshooting
- See [schema.sql](schema.sql) for complete table definitions
