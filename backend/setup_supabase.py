#!/usr/bin/env python3
"""
Setup Django with Supabase PostgreSQL
"""

import os
import sys

def create_supabase_settings():
    """Create settings configuration for Supabase"""
    
    print("🚀 Setting up Django with Supabase")
    print("=" * 40)
    
    # Read current settings
    with open('reunite_backend/settings.py', 'r') as f:
        content = f.read()
    
    # Replace PostgreSQL config with Supabase config
    old_db_config = '''DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': config('DB_NAME', default='reunite_db'),
        'USER': config('DB_USER', default='postgres'),
        'PASSWORD': config('DB_PASSWORD', default='password'),
        'HOST': config('DB_HOST', default='localhost'),
        'PORT': config('DB_PORT', default='5432'),
    }
}'''

    new_db_config = '''# Supabase PostgreSQL Configuration
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': config('SUPABASE_DB_NAME'),
        'USER': config('SUPABASE_DB_USER'),
        'PASSWORD': config('SUPABASE_DB_PASSWORD'),
        'HOST': config('SUPABASE_DB_HOST'),
        'PORT': config('SUPABASE_DB_PORT', default='5432'),
        'OPTIONS': {
            'sslmode': 'require',
        },
    }
}'''
    
    # Replace the database configuration
    updated_content = content.replace(old_db_config, new_db_config)
    
    with open('reunite_backend/settings.py', 'w') as f:
        f.write(updated_content)
    
    print("✅ Settings updated for Supabase")

def create_env_template():
    """Create .env template for Supabase"""
    
    env_content = '''# Supabase Configuration
# Get these from your Supabase project dashboard
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
SUPABASE_SERVICE_KEY=your-service-key-here

# Supabase Database Connection
SUPABASE_DB_HOST=db.your-project.supabase.co
SUPABASE_DB_NAME=postgres
SUPABASE_DB_USER=postgres
SUPABASE_DB_PASSWORD=your-database-password
SUPABASE_DB_PORT=5432

# Django Settings
SECRET_KEY=your-super-secret-django-key-here-make-it-long-and-random
DEBUG=True

# Optional: Email settings
EMAIL_HOST_USER=your-email@gmail.com
EMAIL_HOST_PASSWORD=your-app-password
'''
    
    with open('.env', 'w') as f:
        f.write(env_content)
    
    print("✅ .env file created with Supabase template")

def main():
    print("🌟 SUPABASE + DJANGO SETUP")
    print("=" * 40)
    
    if not os.path.exists('manage.py'):
        print("❌ Run this from the backend directory")
        sys.exit(1)
    
    # Update settings for Supabase
    create_supabase_settings()
    
    # Create .env template
    create_env_template()
    
    print("\n" + "=" * 50)
    print("🎉 Supabase setup completed!")
    
    print("\n📋 Next steps:")
    print("1. Go to https://supabase.com")
    print("2. Create a new project")
    print("3. Get your project credentials")
    print("4. Update .env file with your Supabase credentials")
    print("5. Run: venv\\Scripts\\python manage.py migrate")
    print("6. Run: venv\\Scripts\\python manage.py runserver")
    
    print("\n🔑 You'll need these from Supabase dashboard:")
    print("- Project URL")
    print("- Anon key")
    print("- Service key")
    print("- Database password")
    
    print("\n📖 See SUPABASE_GUIDE.md for detailed instructions")

if __name__ == '__main__':
    main()