#!/usr/bin/env python3
"""
Quick database setup for Supabase
Run this after updating your .env file with Supabase credentials
"""

import os
import sys
import subprocess
import platform

def run_command(command, description):
    """Run a command and handle errors"""
    print(f"\n🔄 {description}...")
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} completed")
        if result.stdout.strip():
            print(result.stdout)
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ {description} failed")
        print(f"Error: {e.stderr}")
        return False

def get_python_command():
    """Get the correct Python command for the platform"""
    if platform.system() == 'Windows':
        return 'venv\\Scripts\\python'
    else:
        return 'venv/bin/python'

def create_migrations():
    """Create Django migrations"""
    print("\n📦 Creating Django Migrations")
    print("=" * 40)
    
    python_cmd = get_python_command()
    apps = ['authentication', 'items', 'matching', 'notifications']
    
    for app in apps:
        run_command(f'{python_cmd} manage.py makemigrations {app}', f'Creating {app} migrations')
    
    return run_command(f'{python_cmd} manage.py migrate', 'Applying migrations to Supabase')

def create_sample_data():
    """Create sample data"""
    print("\n📊 Creating Sample Data")
    print("=" * 40)
    
    python_cmd = get_python_command()
    
    sample_script = '''
import os
import django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'reunite_backend.settings')
django.setup()

from django.contrib.auth.models import User
from authentication.models import UserProfile
from items.models import ItemReport

print("Creating sample users...")

# Create test users
users_data = [
    {
        'username': 'testuser',
        'email': 'user@test.com',
        'password': 'password123',
        'first_name': 'Test',
        'last_name': 'User'
    },
    {
        'username': 'admin',
        'email': 'admin@reunite.com',
        'password': 'admin123',
        'first_name': 'Admin',
        'last_name': 'User'
    },
    {
        'username': 'alex',
        'email': 'alex@test.com',
        'password': 'alex123',
        'first_name': 'Alex',
        'last_name': 'Rivera'
    }
]

for user_data in users_data:
    user, created = User.objects.get_or_create(
        username=user_data['username'],
        defaults={
            'email': user_data['email'],
            'first_name': user_data['first_name'],
            'last_name': user_data['last_name']
        }
    )
    if created:
        user.set_password(user_data['password'])
        user.save()
        print(f"✅ Created user: {user.username}")
        
        # Update profiles
        profile = user.userprofile
        if user.username == 'admin':
            profile.karma = 5000
            profile.is_verified = True
            profile.items_returned = 25
        elif user.username == 'alex':
            profile.karma = 1250
            profile.is_verified = True
            profile.items_returned = 14
        profile.update_tier()
        profile.save()

print("Creating sample items...")

# Create sample items
testuser = User.objects.get(username='testuser')
admin = User.objects.get(username='admin')

items_data = [
    {
        'title': 'Blue MacBook Pro',
        'description': 'Silver 14-inch MacBook Pro with a small scratch on the Apple logo. Left near the charging station in Gate 4.',
        'category': 'Electronics',
        'item_type': 'lost',
        'latitude': 37.7749,
        'longitude': -122.4194,
        'location_name': 'Gate 4, SFO Airport',
        'karma_reward': 150,
        'brand': 'Apple',
        'color': 'Silver',
        'reporter': testuser
    },
    {
        'title': 'Golden Retriever',
        'description': 'Found wandering near the fountain around 3 PM. Very friendly dog, wearing a blue collar with no tags.',
        'category': 'Pets',
        'item_type': 'found',
        'latitude': 37.7849,
        'longitude': -122.4094,
        'location_name': 'Oak Street Park',
        'karma_reward': 300,
        'color': 'Golden',
        'reporter': admin
    },
    {
        'title': 'Apple Laptop',
        'description': 'Found MacBook on table at Starbucks. Appears to be forgotten. Has programming stickers on the back.',
        'category': 'Electronics',
        'item_type': 'found',
        'latitude': 37.7649,
        'longitude': -122.4294,
        'location_name': 'Starbucks Central Plaza',
        'karma_reward': 200,
        'brand': 'Apple',
        'color': 'Space Gray',
        'reporter': admin
    },
    {
        'title': 'Black Wallet',
        'description': 'Lost my black leather wallet with ID and credit cards. Last seen at the coffee shop.',
        'category': 'Personal Items',
        'item_type': 'lost',
        'latitude': 37.7549,
        'longitude': -122.4394,
        'location_name': 'Blue Bottle Coffee',
        'karma_reward': 100,
        'color': 'Black',
        'reporter': testuser
    },
    {
        'title': 'iPhone 15 Pro',
        'description': 'Found iPhone with a clear case and PopSocket. Screen is cracked but phone works.',
        'category': 'Electronics',
        'item_type': 'found',
        'latitude': 37.7949,
        'longitude': -122.3994,
        'location_name': 'Union Square',
        'karma_reward': 250,
        'brand': 'Apple',
        'color': 'Natural Titanium',
        'reporter': admin
    }
]

for item_data in items_data:
    item, created = ItemReport.objects.get_or_create(
        title=item_data['title'],
        reporter=item_data['reporter'],
        defaults=item_data
    )
    if created:
        print(f"✅ Created item: {item.title}")

print("\\n🎉 Sample data created successfully!")
print("\\n👥 Test Accounts:")
print("- Regular User: testuser / password123")
print("- Admin User: admin / admin123") 
print("- High Karma User: alex / alex123")
'''
    
    with open('temp_sample_data.py', 'w') as f:
        f.write(sample_script)
    
    success = run_command(f'{python_cmd} temp_sample_data.py', 'Creating sample data')
    
    # Clean up
    if os.path.exists('temp_sample_data.py'):
        os.remove('temp_sample_data.py')
    
    return success

def main():
    print("🗄️  SUPABASE DATABASE SETUP")
    print("=" * 50)
    
    if not os.path.exists('manage.py'):
        print("❌ Please run this script from the backend directory")
        sys.exit(1)
    
    if not os.path.exists('.env'):
        print("❌ .env file not found!")
        print("Please create .env file with your Supabase credentials")
        print("See SUPABASE_GUIDE.md for instructions")
        sys.exit(1)
    
    print("📋 This script will:")
    print("1. Create Django migrations")
    print("2. Apply migrations to Supabase")
    print("3. Create sample data for testing")
    
    proceed = input("\n🚀 Continue? (y/n): ").lower().startswith('y')
    if not proceed:
        print("Setup cancelled")
        sys.exit(0)
    
    # Create and apply migrations
    if not create_migrations():
        print("❌ Migration failed. Check your Supabase connection.")
        sys.exit(1)
    
    # Create sample data
    create_sample = input("\n📊 Create sample data? (y/n): ").lower().startswith('y')
    if create_sample:
        create_sample_data()
    
    # Create superuser
    create_super = input("\n👤 Create Django superuser? (y/n): ").lower().startswith('y')
    if create_super:
        python_cmd = get_python_command()
        run_command(f'{python_cmd} manage.py createsuperuser', 'Creating superuser')
    
    print("\n" + "=" * 50)
    print("🎉 Database setup completed!")
    
    print("\n🚀 Next steps:")
    print("1. Start server: python manage.py runserver")
    print("2. Visit admin: http://127.0.0.1:8000/admin/")
    print("3. Test API: http://127.0.0.1:8000/api/")
    print("4. Check Supabase dashboard for your tables")
    
    print("\n📱 Ready to connect your Flutter app!")

if __name__ == '__main__':
    main()