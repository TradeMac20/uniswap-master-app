import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthTester {
  static const String baseUrl = 'https://uniswap-backend-byx9.onrender.com/api';

  static Future<void> testAuthEndpoints() async {
    print('🔍 Testing Authentication Endpoints...\n');

    try {
      // 1. Test Health Check
      print('1. Testing health check...');
      final healthResponse = await http.get(Uri.parse('$baseUrl/health'));
      print('Health Status: ${healthResponse.statusCode}');
      if (healthResponse.statusCode == 200) {
        final healthData = jsonDecode(healthResponse.body);
        print('✅ Backend is running: ${healthData['status']}');
      } else {
        print('❌ Backend health check failed');
        return;
      }
      print('');

      // 2. Test Registration
      print('2. Testing user registration...');
      final registerData = {
        'first_name': 'Test',
        'last_name': 'User',
        'email': 'test${DateTime.now().millisecondsSinceEpoch}@example.com',
        'password': 'testpassword123'
      };

      final registerResponse = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(registerData),
      );

      print('Registration Status: ${registerResponse.statusCode}');
      if (registerResponse.statusCode == 201) {
        final registerResult = jsonDecode(registerResponse.body);
        print('✅ Registration successful');
        print('User ID: ${registerResult['data']['user']['user_id']}');
        print('Token: ${registerResult['data']['accessToken']?.substring(0, 50)}...');
      } else {
        print('❌ Registration failed: ${registerResponse.body}');
        return;
      }
      print('');

      // 3. Test Login
      print('3. Testing user login...');
      final loginData = {
        'email': registerData['email'],
        'password': registerData['password']
      };

      final loginResponse = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(loginData),
      );

      print('Login Status: ${loginResponse.statusCode}');
      if (loginResponse.statusCode == 200) {
        final loginResult = jsonDecode(loginResponse.body);
        print('✅ Login successful');
        final token = loginResult['data']['accessToken'];
        print('Token received: ${token?.substring(0, 50)}...');
      } else {
        print('❌ Login failed: ${loginResponse.body}');
        return;
      }
      print('');

      // 4. Test Protected Route
      print('4. Testing protected route...');
      final protectedResponse = await http.get(
        Uri.parse('$baseUrl/users/profile/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${jsonDecode(loginResponse.body)['data']['accessToken']}'
        },
      );

      print('Protected Route Status: ${protectedResponse.statusCode}');
      if (protectedResponse.statusCode == 200) {
        print('✅ Protected route accessible');
        final userData = jsonDecode(protectedResponse.body);
        print('User: ${userData['data']['user']['first_name']} ${userData['data']['user']['last_name']}');
      } else {
        print('❌ Protected route failed: ${protectedResponse.body}');
      }
      print('');

      // 5. Test Items Endpoint
      print('5. Testing items endpoint...');
      final itemsResponse = await http.get(Uri.parse('$baseUrl/items'));
      print('Items Status: ${itemsResponse.statusCode}');
      if (itemsResponse.statusCode == 200) {
        final itemsData = jsonDecode(itemsResponse.body);
        print('✅ Items endpoint working');
        print('Items count: ${itemsData['data']['items'].length}');
      } else {
        print('❌ Items endpoint failed: ${itemsResponse.body}');
      }

      print('\n🎉 All authentication tests completed!');

    } catch (error) {
      print('❌ Test failed with error: $error');
      print('\n🔧 Possible Issues:');
      print('1. Backend server not running');
      print('2. Database connection issues');
      print('3. CORS configuration problems');
      print('4. Network connectivity issues');
      print('5. Invalid API endpoints');
    }
  }
}

void main() async {
  await AuthTester.testAuthEndpoints();
}