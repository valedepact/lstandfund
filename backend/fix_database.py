#!/usr/bin/env python3
"""
Quick fix for database configuration
"""

import os

def fix_settings_for_sqlite():
    """Update settings.py to use SQLite instead of PostgreSQL"""
    
    settings_file = 'reunite_backend/settings.py'
    
    if not os.path.exists(settings_file):
        print("❌ settings.py not found")
        return False
    
    with open(settings_file, 'r') as f:
        content = f.read()
    
    # Replace PostgreSQL config with SQLite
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

    new_db_config = '''# PostgreSQL Configuration (commented out for development)
# DATABASES = {
#     'default': {
#         'ENGINE': 'django.db.backends.postgresql',
#         'NAME': config('DB_NAME', default='reunite_db'),
#         'USER': config('DB_USER', default='postgres'),
#         'PASSWORD': config('DB_PASSWORD', default='password'),
#         'HOST': config('DB_HOST', default='localhost'),
#         'PORT': config('DB_PORT', default='5432'),
#     }
# }

# SQLite Configuration (for development)
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}'''
    
    # Replace the database configuration
    updated_content = content.replace(old_db_config, new_db_config)
    
    with open(settings_file, 'w') as f:
        f.write(updated_content)
    
    print("✅ Settings updated to use SQLite")
    return True

def main():
    print("🔧 Fixing Database Configuration")
    print("=" * 40)
    
    if fix_settings_for_sqlite():
        print("\n✅ Database configuration fixed!")
        print("\nNow run:")
        print("venv\\Scripts\\python manage.py migrate")
        print("venv\\Scripts\\python manage.py runserver")
    else:
        print("❌ Failed to fix configuration")

if __name__ == '__main__':
    main()