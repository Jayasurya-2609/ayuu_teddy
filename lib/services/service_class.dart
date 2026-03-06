import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constant.dart';

class ApiService {




  Future<String?> getLoggedInUser() async {
    final url = Uri.parse("$baseUrl/api/method/frappe.auth.get_logged_user");

    try {
      final response = await http.get(
        url,
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Logged-in user: $data");
        return data["message"];
      } else {
        print("Failed to fetch logged user: ${response.body}");
        return null;
      }
    } catch (e) {
      print("Error fetching logged user: $e");
      return null;
    }
  }

  Future<List<dynamic>> getCustomersWithApiKey() async {
    final url = Uri.parse("$baseUrl/api/resource/Customer");

    const apiKey = "2f19ee19a831c23";
    const apiSecret = "fa951ea70fc7739";

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret"
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Customers: $data");
        return data["data"];
      } else {
        print("Failed: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Error: $e");
      return [];
    }
  }

  // $baseUrl/api/method/my_api_app.api_methods.vendor_managed_inventry.get_customer_user_details

  Future<List<dynamic>> getCompanyList() async {
    final url = Uri.parse(
        "$baseUrl/api/method/my_api_app.api_methods.any.get_company_list");

    const apiKey = "2f19ee19a831c23";
    const apiSecret = "fa951ea70fc7739";

    try {
      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "token $apiKey:$apiSecret",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print("Company List: $data");
        return data["message"]["companies"];
      } else {
        print("Error: ${response.body}");
        return [];
      }
    } catch (e) {
      print("Exception: $e");
      return [];
    }
  }
}
