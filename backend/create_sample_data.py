#!/usr/bin/env python3
"""
Create sample data for SQLite database
"""

import os
import django

# Setup Django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'reunite_backend.settings')
django.setup()

from django.contrib.auth.models import User
from authentication.models import UserProfile
from items.models import ItemReport

def create_sample_data():
    print("🚀 Creating sample data for SQLite database")
    print("=" * 50)
    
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
    
    print("👥 Creating users...")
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
        else:
            print(f"⚠️  User {user.username} already exists")
    
    # Create sample items
    print("\n📱 Creating sample items...")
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
        else:
            print(f"⚠️  Item '{item.title}' already exists")
    
    print("\n" + "=" * 50)
    print("🎉 Sample data created successfully!")
    
    print("\n👥 Test Accounts:")
    print("- Regular User: testuser / password123")
    print("- Admin User: admin / admin123") 
    print("- High Karma User: alex / alex123")
    
    print(f"\n📊 Database Stats:")
    print(f"- Users: {User.objects.count()}")
    print(f"- Items: {ItemReport.objects.count()}")
    print(f"- Lost Items: {ItemReport.objects.filter(item_type='lost').count()}")
    print(f"- Found Items: {ItemReport.objects.filter(item_type='found').count()}")

if __name__ == '__main__':
    create_sample_data()