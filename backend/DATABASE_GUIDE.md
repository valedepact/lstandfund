# 🗄️ DATABASE SETUP GUIDE

## Quick Setup (Recommended)

### Option 1: Automated Database Setup
```bash
cd backend
python database_setup.py
```

This script will:
- ✅ Choose between SQLite or PostgreSQL
- ✅ Create database and tables
- ✅ Create sample data
- ✅ Set up admin user

### Option 2: Manual Setup

#### For Development (SQLite - Easiest)
```bash
# 1. Update settings.py to use SQLite
# 2. Create migrations
python create_migrations.py

# 3. Create superuser
python manage.py createsuperuser
```

#### For Production (PostgreSQL)
```bash
# 1. Install PostgreSQL
# 2. Create database
createdb reunite_db

# 3. Update .env file
# 4. Run migrations
python create_migrations.py
```

## Database Options

### 🚀 SQLite (Development)
**Pros:**
- ✅ No installation required
- ✅ Zero configuration
- ✅ Perfect for development
- ✅ File-based database

**Setup:**
```python
# In settings.py
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
```

### 🐘 PostgreSQL (Production)
**Pros:**
- ✅ Production ready
- ✅ Better performance
- ✅ Advanced features
- ✅ Scalable

**Setup:**
1. Install PostgreSQL
2. Create database: `createdb reunite_db`
3. Update `.env` file:
```env
DB_NAME=reunite_db
DB_USER=postgres
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
```

## Database Schema

### Core Tables Created:

#### Authentication
- `auth_user` - Django users
- `authentication_userprofile` - Extended user profiles
  - Karma points & tiers
  - Verification status
  - Community patrol tracking

#### Items
- `items_itemreport` - Lost/found items
  - Title, description, category
  - GPS coordinates
  - Images and metadata
- `items_itemimage` - Additional item images
- `items_itemfavorite` - User favorites

#### AI Matching
- `matching_smartmatch` - AI match results
  - Confidence scores
  - Match confirmation
- `matching_matchfeedback` - User feedback

#### Notifications
- `notifications_notification` - User notifications
- `notifications_proximityalert` - Location alerts

## Sample Data

The setup creates test accounts:

### Users
- **Regular User**: `user@test.com` / `password123`
- **Admin User**: `admin@reunite.com` / `admin123`  
- **High Karma**: `alex@test.com` / `alex123`

### Items
- Lost MacBook Pro (Electronics)
- Found Golden Retriever (Pets)
- Found Apple Laptop (Electronics)

## Database Commands

### Migrations
```bash
# Create migrations
python manage.py makemigrations

# Apply migrations  
python manage.py migrate

# Reset database (careful!)
python manage.py flush
```

### Data Management
```bash
# Create superuser
python manage.py createsuperuser

# Load sample data
python manage.py loaddata sample_data.json

# Backup database
python manage.py dumpdata > backup.json
```

### Database Shell
```bash
# Django shell
python manage.py shell

# Database shell
python manage.py dbshell
```

## Troubleshooting

### Common Issues:

#### "No module named 'psycopg2'"
```bash
pip install psycopg2-binary
```

#### "Database doesn't exist"
```bash
createdb your_database_name
```

#### "Permission denied"
```bash
# Check PostgreSQL is running
sudo service postgresql start

# Check user permissions
sudo -u postgres createuser --interactive
```

#### Migration conflicts
```bash
# Reset migrations (careful!)
python manage.py migrate --fake-initial
```

### SQLite Issues:
- File permissions: Check `db.sqlite3` is writable
- Locked database: Close any DB browser tools

### PostgreSQL Issues:
- Connection refused: Check PostgreSQL is running
- Authentication failed: Check username/password in `.env`
- Database not found: Create database first

## Production Considerations

### Performance
- Use PostgreSQL for production
- Add database indexes
- Configure connection pooling

### Security
- Use environment variables for credentials
- Enable SSL connections
- Regular backups

### Scaling
- Database replication
- Read/write splitting
- Caching layer (Redis)

## Quick Commands Summary

```bash
# Complete setup
python database_setup.py

# Just migrations
python create_migrations.py

# Start fresh
python manage.py flush
python create_migrations.py

# Admin access
python manage.py createsuperuser
```

Your database is now ready for the Reunite app! 🚀