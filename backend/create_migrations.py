#!/usr/bin/env python3
"""
Create Django migrations for all apps
"""

import os
import sys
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

def main():
    print("🔄 Creating Django Migrations")
    print("=" * 40)
    
    # Check if we're in the right directory
    if not os.path.exists('manage.py'):
        print("❌ Please run this from the backend directory")
        sys.exit(1)
    
    # Determine Python command
    if platform.system() == 'Windows':
        python_cmd = 'venv\\Scripts\\python'
    else:
        python_cmd = 'venv/bin/python'
    
    # Check if virtual environment exists
    if not os.path.exists('venv'):
        print("❌ Virtual environment not found. Run setup_and_run.py first")
        sys.exit(1)
    
    # Create migrations for each app
    apps = ['authentication', 'items', 'matching', 'notifications']
    
    print("Creating migrations for all apps...")
    
    for app in apps:
        print(f"\n📦 {app.title()} App:")
        run_command(f'{python_cmd} manage.py makemigrations {app}', f'Creating {app} migrations')
    
    # Create general migrations
    print(f"\n📦 General Migrations:")
    run_command(f'{python_cmd} manage.py makemigrations', 'Creating general migrations')
    
    # Run migrations
    print(f"\n🚀 Applying Migrations:")
    if run_command(f'{python_cmd} manage.py migrate', 'Applying all migrations'):
        print("\n✅ All migrations completed successfully!")
        print("\n📋 Database tables created:")
        print("- User authentication & profiles")
        print("- Item reports & images")
        print("- AI matching system")
        print("- Notifications & alerts")
    else:
        print("\n❌ Migration failed!")
        print("Check your database configuration in settings.py")

if __name__ == '__main__':
    main()