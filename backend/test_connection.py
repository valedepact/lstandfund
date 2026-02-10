#!/usr/bin/env python3
"""
Test Supabase connection with current credentials
"""

import os
import sys
from decouple import config

def test_connection():
    print("🔍 Testing Supabase Connection")
    print("=" * 40)
    
    # Load environment variables
    try:
        supabase_url = config('SUPABASE_URL')
        supabase_db_host = config('SUPABASE_DB_HOST')
        supabase_db_password = config('SUPABASE_DB_PASSWORD')
        
        print(f"✅ Supabase URL: {supabase_url}")
        print(f"✅ Database Host: {supabase_db_host}")
        
        if supabase_db_password == 'your-database-password':
            print("❌ Database password not set!")
            print("Please update SUPABASE_DB_PASSWORD in .env file")
            return False
        else:
            print("✅ Database password is set")
            
        # Test Django settings
        os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'reunite_backend.settings')
        import django
        django.setup()
        
        from django.db import connection
        
        print("\n🔄 Testing database connection...")
        
        # Test connection
        with connection.cursor() as cursor:
            cursor.execute("SELECT version();")
            version = cursor.fetchone()[0]
            print(f"✅ Connected to PostgreSQL: {version}")
            
        print("\n🎉 Connection successful!")
        print("You can now run: python setup_database.py")
        return True
        
    except Exception as e:
        print(f"❌ Connection failed: {e}")
        print("\n🔧 Please check:")
        print("1. SUPABASE_DB_PASSWORD is set correctly")
        print("2. Your Supabase project is active")
        print("3. Database credentials are correct")
        return False

if __name__ == '__main__':
    test_connection()