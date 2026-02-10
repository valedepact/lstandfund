#!/usr/bin/env python3
"""
One-command fix for database issues
"""

import os
import subprocess
import platform

def run_command(command, description):
    """Run a command and handle errors"""
    print(f"🔄 {description}...")
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        print(f"✅ {description} completed")
        if result.stdout:
            print(result.stdout)
        return True
    except subprocess.CalledProcessError as e:
        print(f"❌ {description} failed")
        if e.stderr:
            print(f"Error: {e.stderr}")
        return False

def fix_settings():
    """Fix settings.py to use SQLite"""
    print("🔧 Fixing database configuration...")
    
    # Read current settings
    with open('reunite_backend/settings.py', 'r') as f:
        content = f.read()
    
    # Replace PostgreSQL config with SQLite
    if 'postgresql' in content:
        # Comment out PostgreSQL section
        content = content.replace(
            "DATABASES = {\n    'default': {\n        'ENGINE': 'django.db.backends.postgresql',",
            "# PostgreSQL (commented out)\n# DATABASES = {\n#     'default': {\n#         'ENGINE': 'django.db.backends.postgresql',"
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
        content = content.replace(insertion_point, sqlite_config + "\n\n" + insertion_point)
        
        with open('reunite_backend/settings.py', 'w') as f:
            f.write(content)
        
        print("✅ Settings updated to use SQLite")
    else:
        print("✅ Settings already configured")

def main():
    print("🚀 QUICK FIX - DJANGO DATABASE")
    print("=" * 40)
    
    if not os.path.exists('manage.py'):
        print("❌ Run this from the backend directory")
        return
    
    # Fix settings
    fix_settings()
    
    # Determine Python command
    python_cmd = 'venv\\Scripts\\python'
    
    # Run migrations
    print("\n🔄 Running migrations...")
    if run_command(f'{python_cmd} manage.py migrate', 'Database migration'):
        print("\n🎉 SUCCESS! Database is ready!")
        
        # Ask about superuser
        create_super = input("\n👤 Create admin user? (y/n): ").lower().startswith('y')
        if create_super:
            run_command(f'{python_cmd} manage.py createsuperuser', 'Creating admin user')
        
        print("\n🚀 Ready to start server!")
        print("Run: venv\\Scripts\\python manage.py runserver")
        
        # Ask if they want to start server
        start_server = input("\nStart server now? (y/n): ").lower().startswith('y')
        if start_server:
            print("\n🌐 Starting Django server...")
            print("Visit: http://127.0.0.1:8000/admin/")
            print("API: http://127.0.0.1:8000/api/")
            print("\nPress Ctrl+C to stop")
            try:
                subprocess.run(f'{python_cmd} manage.py runserver', shell=True)
            except KeyboardInterrupt:
                print("\n👋 Server stopped!")
    else:
        print("\n❌ Migration failed. Check the error above.")

if __name__ == '__main__':
    main()