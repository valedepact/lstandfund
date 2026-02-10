# 🚀 Supabase Integration Guide

Your Django backend is now configured for Supabase! Follow these steps to complete the setup.

## 📋 What's Already Done

✅ Django settings updated for Supabase PostgreSQL  
✅ `.env` template created with Supabase variables  
✅ Database configuration with SSL support  

## 🔧 Step 1: Create Supabase Project

1. Go to [https://supabase.com](https://supabase.com)
2. Sign up/Login to your account
3. Click "New Project"
4. Choose your organization
5. Fill in project details:
   - **Name**: `reunite-app` (or your preferred name)
   - **Database Password**: Choose a strong password
   - **Region**: Select closest to your location
6. Click "Create new project"
7. Wait for project to be ready (2-3 minutes)

## 🔑 Step 2: Get Your Credentials

From your Supabase project dashboard:

### Database Settings
1. Go to **Settings** → **Database**
2. Scroll down to **Connection parameters**
3. Note down:
   - **Host**: `db.xxx.supabase.co`
   - **Database name**: `postgres`
   - **Username**: `postgres`
   - **Password**: (the one you set during project creation)
   - **Port**: `5432`

### API Settings
1. Go to **Settings** → **API**
2. Note down:
   - **Project URL**: `https://xxx.supabase.co`
   - **anon public key**: `eyJ...` (long string)
   - **service_role key**: `eyJ...` (long string, keep secret!)

## 📝 Step 3: Update .env File

Update your `backend/.env` file with your actual Supabase credentials:

```env
# Supabase Configuration
SUPABASE_URL=https://your-actual-project-id.supabase.co
SUPABASE_ANON_KEY=your-actual-anon-key-here
SUPABASE_SERVICE_KEY=your-actual-service-key-here

# Supabase Database Connection
SUPABASE_DB_HOST=db.your-actual-project-id.supabase.co
SUPABASE_DB_NAME=postgres
SUPABASE_DB_USER=postgres
SUPABASE_DB_PASSWORD=your-actual-database-password
SUPABASE_DB_PORT=5432

# Django Settings
SECRET_KEY=your-super-secret-django-key-here-make-it-long-and-random
DEBUG=True
```

## 🗄️ Step 4: Create Database Tables

Run these commands in your backend directory:

```bash
# Activate virtual environment (Windows)
venv\Scripts\activate

# Create migrations
python manage.py makemigrations authentication
python manage.py makemigrations items
python manage.py makemigrations matching
python manage.py makemigrations notifications

# Apply migrations to Supabase
python manage.py migrate

# Create superuser for admin access
python manage.py createsuperuser
```

## 📊 Step 5: Add Sample Data

Create sample data for testing:

```bash
python manage.py shell
```

Then paste this code:

```python
from django.contrib.auth.models import User
from authentication.models import UserProfile
from items.models import ItemReport

# Create test users
users_data = [
    {'username': 'testuser', 'email': 'user@test.com', 'password': 'password123'},
    {'username': 'admin', 'email': 'admin@reunite.com', 'password': 'admin123'},
]

for user_data in users_data:
    user, created = User.objects.get_or_create(
        username=user_data['username'],
        defaults={'email': user_data['email']}
    )
    if created:
        user.set_password(user_data['password'])
        user.save()
        print(f"Created user: {user.username}")

# Create sample items
testuser = User.objects.get(username='testuser')
items_data = [
    {
        'title': 'Blue MacBook Pro',
        'description': 'Silver 14-inch with a small scratch on the logo',
        'category': 'Electronics',
        'item_type': 'lost',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'location_name': 'Gate 4, Airport',
        'karma_reward': 150,
        'reporter': testuser
    },
    {
        'title': 'Golden Retriever',
        'description': 'Found wandering near the fountain',
        'category': 'Pets',
        'item_type': 'found',
        'latitude': 37.7849,
        'longitude': -122.4094,
        'location_name': 'Oak Street Park',
        'karma_reward': 300,
        'reporter': testuser
    }
]

for item_data in items_data:
    item, created = ItemReport.objects.get_or_create(
        title=item_data['title'],
        defaults=item_data
    )
    if created:
        print(f"Created item: {item.title}")

print("Sample data created!")
exit()
```

## 🚀 Step 6: Start the Server

```bash
python manage.py runserver
```

## 🧪 Step 7: Test Your API

Visit these URLs to test:

- **Admin Panel**: http://127.0.0.1:8000/admin/
- **API Root**: http://127.0.0.1:8000/api/
- **Items API**: http://127.0.0.1:8000/api/items/
- **Auth API**: http://127.0.0.1:8000/api/auth/

## 🔍 Verify Supabase Connection

1. Go to your Supabase dashboard
2. Click **Table Editor**
3. You should see your Django tables:
   - `auth_user`
   - `authentication_userprofile`
   - `items_itemreport`
   - `matching_smartmatch`
   - And more...

## 🎯 Next Steps

1. **Flutter Integration**: Update your Flutter app to use the Django API
2. **Image Upload**: Configure Supabase Storage for item images
3. **Real-time**: Set up WebSocket notifications
4. **Deployment**: Deploy to production when ready

## 🆘 Troubleshooting

### Connection Issues
- Double-check your `.env` credentials
- Ensure your Supabase project is active
- Check if your IP is allowed (Supabase allows all by default)

### Migration Errors
```bash
# Reset migrations if needed
python manage.py migrate --fake-initial
```

### SSL Certificate Issues
Add this to your Django settings if needed:
```python
DATABASES['default']['OPTIONS']['sslmode'] = 'require'
```

## 🔐 Security Notes

- Never commit your `.env` file to version control
- Keep your `service_role` key secret
- Use `anon` key for client-side operations
- Enable Row Level Security (RLS) in Supabase for production

---

Your Django backend is now ready with Supabase! 🎉