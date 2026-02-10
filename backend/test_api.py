#!/usr/bin/env python3
"""
Test API endpoints to verify everything is working
"""

import requests
import json

BASE_URL = 'http://127.0.0.1:8000'

def test_endpoint(endpoint, method='GET', data=None, auth=None):
    """Test an API endpoint"""
    url = f"{BASE_URL}{endpoint}"
    headers = {'Content-Type': 'application/json'}
    
    if auth:
        headers['Authorization'] = f'Bearer {auth}'
    
    try:
        if method == 'GET':
            response = requests.get(url, headers=headers)
        elif method == 'POST':
            response = requests.post(url, headers=headers, json=data)
        
        print(f"\n🔍 {method} {endpoint}")
        print(f"Status: {response.status_code}")
        
        if response.status_code < 400:
            print("✅ Success")
            if response.content:
                try:
                    data = response.json()
                    if isinstance(data, dict) and 'count' in data:
                        print(f"Count: {data['count']}")
                    elif isinstance(data, list):
                        print(f"Items: {len(data)}")
                    else:
                        print(f"Response: {str(data)[:100]}...")
                except:
                    print(f"Response: {response.text[:100]}...")
        else:
            print("❌ Error")
            print(f"Error: {response.text}")
            
    except requests.exceptions.ConnectionError:
        print(f"❌ Connection failed - is the server running?")
    except Exception as e:
        print(f"❌ Error: {e}")

def main():
    print("🧪 API ENDPOINT TESTING")
    print("=" * 40)
    print("Make sure your Django server is running:")
    print("python manage.py runserver")
    print("=" * 40)
    
    # Test basic endpoints
    endpoints = [
        '/api/',
        '/api/items/',
        '/api/auth/users/',
        '/admin/',
    ]
    
    for endpoint in endpoints:
        test_endpoint(endpoint)
    
    print("\n" + "=" * 40)
    print("🎯 Test Results Summary:")
    print("- If you see ✅ Success for /api/ endpoints, your backend is working!")
    print("- If you see ❌ Connection failed, start the server first")
    print("- Admin panel should return HTML (status 200)")
    
    print("\n📱 Ready to connect your Flutter app!")
    print("Use these endpoints in your Flutter HTTP requests:")
    print("- Items: http://127.0.0.1:8000/api/items/")
    print("- Auth: http://127.0.0.1:8000/api/auth/")

if __name__ == '__main__':
    main()