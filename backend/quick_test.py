#!/usr/bin/env python3
"""
Quick test of API endpoints
"""

import requests
import json

def test_api():
    base_url = 'http://127.0.0.1:8000'
    
    print("🧪 Testing Django API")
    print("=" * 30)
    
    # Test endpoints
    endpoints = [
        '/admin/',
        '/api/',
        '/api/items/',
        '/api/auth/users/',
    ]
    
    for endpoint in endpoints:
        try:
            url = f"{base_url}{endpoint}"
            response = requests.get(url, timeout=5)
            
            print(f"\n🔍 GET {endpoint}")
            print(f"Status: {response.status_code}")
            
            if response.status_code < 400:
                print("✅ Success")
                if 'json' in response.headers.get('content-type', ''):
                    try:
                        data = response.json()
                        if isinstance(data, dict) and 'count' in data:
                            print(f"Count: {data['count']}")
                        elif isinstance(data, list):
                            print(f"Items: {len(data)}")
                    except:
                        pass
            else:
                print("❌ Error")
                
        except requests.exceptions.ConnectionError:
            print(f"❌ {endpoint} - Connection failed")
        except Exception as e:
            print(f"❌ {endpoint} - Error: {e}")
    
    print("\n" + "=" * 30)
    print("🎉 API Test Complete!")
    print("\n📱 Ready for Flutter integration!")
    print("- Server: http://127.0.0.1:8000")
    print("- Admin: http://127.0.0.1:8000/admin/")
    print("- API: http://127.0.0.1:8000/api/")

if __name__ == '__main__':
    test_api()