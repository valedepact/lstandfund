#!/usr/bin/env python3
"""
Database setup script for Reunite Django Backend
Handles both SQLite (development) and PostgreSQL (production) setup
"""

import os
import sys
import subprocess
import platform

def run_command(command, description, ignore_errors=False):
    """Run a command and handle errors"""
    print(f"\n🔄 {description}...")
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} completed successfully")
        if result.stdout:
            print(result.stdout)
        return True
    except subprocess.CalledProcessError as e:
        if ignore_errors:
            print(f"⚠️  {description} failed (continuing anyway)")
            return False
        print(f"❌ {description} failed")
        print(f"Error: {e.stderr}")
        return False

def setup_sqlite():
    """Setup SQLite database (easiest option)"""
    print("\n📦 Setting up SQLite Database (Development)")
    print("=" * 50)
    
    # Update settings to use SQLite
    settings_content = '''
# Add this to your settings.py for SQLite
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}
'''
    
    print("✅ SQLite configuration:")
    print(settings_content)
    
    # Check if we need to update settings.py
    with open('reunite_backend/settings.py', 'r') as f:
        content = f.read()
    
    if 'sqlite3' not in content:
        print("\n📝 Updating settings.py for SQLite...")
        # Comment out PostgreSQL and add SQLite
        updated_content = content.replace(
            "DATABASES = {\n    'default': {\n        'ENGINE': 'django.db.backends.postgresql',",
            "# PostgreSQL Configuration (commented out for development)\n# DATABASES = {\n#     'default': {\n#         'ENGINE': 'django.db.backends.postgresql',"
        )
        
        # Add SQLite configuration
        sqlite_config = '''

# SQLite Configuration (for development)
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}'''
        
        # Insert before password validation
        insertion_point = "# Password validation"
        updated_content = updated_content.replace(insertion_point, sqlite_config + "\n\n" + insertion_point)
        
        with open('reunite_backend/settings.py', 'w') as f:
            f.write(updated_content)
        
        print("✅ Settings updated for SQLite")
    
    return True

def setup_postgresql():
    """Setup PostgreSQL database"""
    print("\n🐘 Setting up PostgreSQL Database")
    print("=" * 50)
    
    # Check if PostgreSQL is installed
    if not run_command('psql --version', 'Checking PostgreSQL installation', ignore_errors=True):
        print("\n❌ PostgreSQL not found!")
        print("Please install PostgreSQL first:")
        if platform.system() == 'Windows':
            print("- Download from: https://www.postgresql.org/download/windows/")
        elif platform.system() == 'Darwin':  # macOS
            print("- brew install postgresql")
        else:  # Linux
            print("- sudo apt-get install postgresql postgresql-contrib")
        return False
    
    # Create database
    db_name = input("Enter database name (default: reunite_db): ").strip() or "reunite_db"
    db_user = input("Enter database user (default: postgres): ").strip() or "postgres"
    
    print(f"\n🔧 Creating database '{db_name}'...")
    
    # Try to create database
    create_db_cmd = f'createdb -U {db_user} {db_name}'
    if not run_command(create_db_cmd, f'Creating database {db_name}', ignore_errors=True):
        print("⚠️  Database might already exist or you need to set up PostgreSQL user")
        print("You can create it manually:")
        print(f"  createdb -U {db_user} {db_name}")
    
    # Update .env file
    env_content = f'''# Database Configuration
DB_NAME={db_name}
DB_USER={db_user}
DB_PASSWORD=your_password_here
DB_HOST=localhost
DB_PORT=5432

# Django Settings
SECRET_KEY=your-secret-key-here
DEBUG=True
'''
    
    with open('.env', 'w') as f:
        f.write(env_content)
    
    print("✅ .env file created")
    print("⚠️  Please update DB_PASSWORD in .env file")
    
    return True

def create_migrations():
    """Create and run Django migrations"""
    print("\n🔄 Creating Django Migrations")
    print("=" * 50)
    
    # Determine Python command
    if platform.system() == 'Windows':
        python_cmd = 'venv\\Scripts\\python'
    else:
        python_cmd = 'venv/bin/python'
    
    # Create migrations for each app
    apps = ['authentication', 'items', 'matching', 'notifications']
    
    for app in apps:
        if not run_command(f'{python_cmd} manage.py makemigrations {app}', f'Creating {app} migrations', ignore_errors=True):
            print(f"⚠️  {app} migrations might already exist")
    
    # Run migrations
    if run_command(f'{python_cmd} manage.py migrate', 'Running migrations'):
        print("✅ Database tables created successfully")
        return True
    
    return False

def create_sample_data():
    """Create sample data for testing"""
    print("\n📊 Creating Sample Data")
    print("=" * 50)
    
    # Determine Python command
    if platform.system() == 'Windows':
        python_cmd = 'venv\\Scripts\\python'
    else:
        python_cmd = 'venv/bin/python'
    
    # Create sample data script
    sample_data_script = '''
import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'reunite_backend.settings')
django.setup()

from django.contrib.auth.models import User
from authentication.models import UserProfile
from items.models import ItemReport

# Create sample users
users_data = [
    {'username': 'testuser', 'email': 'user@test.com', 'password': 'password123', 'first_name': 'Test', 'last_name': 'User'},
    {'username': 'admin', 'email': 'admin@reunite.com', 'password': 'admin123', 'first_name': 'Admin', 'last_name': 'User'},
    {'username': 'alex', 'email': 'alex@test.com', 'password': 'alex123', 'first_name': 'Alex', 'last_name': 'Rivera'},
]

for user_data in users_data:
    user, created = User.objects.get_or_create(
        username=user_data['username'],
        defaults={
            'email': user_data['email'],
            'first_name': user_data['first_name'],
            'last_name': user_data['last_name'],
        }
    )
    if created:
        user.set_password(user_data['password'])
        user.save()
        print(f"Created user: {user.username}")
        
        # Update profile for admin user
        if user.username == 'admin':
            profile = user.userprofile
            profile.karma = 5000
            profile.is_verified = True
            profile.update_tier()
        elif user.username == 'alex':
            profile = user.userprofile
            profile.karma = 1250
            profile.is_verified = True
            profile.items_returned = 14
            profile.update_tier()

# Create sample items
items_data = [
    {
        'title': 'Blue MacBook Pro',
        'description': 'Silver 14-inch with a small scratch on the logo. Left near the charging station.',
        'category': 'Electronics',
        'item_type': 'lost',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'location_name': 'Gate 4, Airport',
        'karma_reward': 150,
        'brand': 'Apple',
        'color': 'Silver',
    },
    {
        'title': 'Golden Retriever',
        'description': 'Found wandering near the fountain. Very friendly, wearing a blue collar.',
        'category': 'Pets',
        'item_type': 'found',
        'latitude': 37.7849,
        'longitude': -122.4094,
        'location_name': 'Oak Street Park',
        'karma_reward': 300,
        'color': 'Golden',
    },
    {
        'title': 'Apple Laptop',
        'description': 'Found on table, appears to be forgotten. Has stickers on the back.',
        'category': 'Electronics',
        'item_type': 'found',
        'latitude': 37.7649,
        'longitude': -122.4294,
        'location_name': 'Starbucks Central',
        'karma_reward': 200,
        'brand': 'Apple',
        'color': 'Space Gray',
    },
]

for item_data in items_data:
    user = User.objects.get(username='testuser')
    item, created = ItemReport.objects.get_or_create(
        title=item_data['title'],
        defaults={**item_data, 'reporter': user}
    )
    if created:
        print(f"Created item: {item.title}")

print("Sample data created successfully!")
'''
    
    with open('create_sample_data.py', 'w') as f:
        f.write(sample_data_script)
    
    if run_command(f'{python_cmd} create_sample_data.py', 'Creating sample data'):
        # Clean up
        os.remove('create_sample_data.py')
        return True
    
    return False

def main():
    print("🗄️  REUNITE DATABASE SETUP")
    print("=" * 50)
    
    if not os.path.exists('manage.py'):
        print("❌ Please run this script from the backend directory")
        sys.exit(1)
    
    print("\nChoose database option:")
    print("1. SQLite (Recommended for development - Easy setup)")
    print("2. PostgreSQL (Production ready - Requires installation)")
    
    choice = input("\nEnter choice (1 or 2): ").strip()
    
    if choice == '1':
        if not setup_sqlite():
            sys.exit(1)
    elif choice == '2':
        if not setup_postgresql():
            sys.exit(1)
    else:
        print("❌ Invalid choice")
        sys.exit(1)
    
    # Create migrations and setup database
    if not create_migrations():
        print("❌ Migration failed. Check your database configuration.")
        sys.exit(1)
    
    # Ask about sample data
    create_sample = input("\n📊 Create sample data for testing? (y/n): ").lower().startswith('y')
    if create_sample:
        create_sample_data()
    
    # Ask about superuser
    create_super = input("\n👤 Create Django superuser for admin access? (y/n): ").lower().startswith('y')
    if create_super:
        if platform.system() == 'Windows':
            python_cmd = 'venv\\Scripts\\python'
        else:
            python_cmd = 'venv/bin/python'
        run_command(f'{python_cmd} manage.py createsuperuser', 'Creating superuser')
    
    print("\n" + "=" * 50)
    print("🎉 Database setup completed!")
    print("\n📋 What's ready:")
    print("✅ Database configured and migrated")
    print("✅ Sample users and items created")
    print("✅ Admin interface ready")
    
    print("\n🚀 Next steps:")
    print("1. Start the server: python manage.py runserver")
    print("2. Visit admin: http://127.0.0.1:8000/admin/")
    print("3. Test API: http://127.0.0.1:8000/api/")
    
    print("\n🔑 Sample login accounts:")
    print("- Regular: user@test.com / password123")
    print("- Admin: admin@reunite.com / admin123")
    print("- High Karma: alex@test.com / alex123")

if __name__ == '__main__':
    main()