import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';

class AddressService {
  static Future<String?> getAddress({
    required double lat,
    required double lng,
  }) async {
    if (kIsWeb) {
      return _getWebAddress(lat, lng);
    } else {
      return _getMobileAddress(lat, lng);
    }
  }

  static Future<String?> _getWebAddress(double lat, double lon) async {
    final url =
        'https://api.bigdatacloud.net/data/reverse-geocode-client'
        '?latitude=$lat&longitude=$lon&localityLanguage=en';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print("data : $data");
      final parts = <String>[];

      void add(String? v) {
        if (v != null && v
            .trim()
            .isNotEmpty) {
          parts.add(v.trim());
        }
      }

      add(data['houseNumber']);
      add(data['road']);
      add(data['locality']);
      add(data['city']);
      add(data['principalSubdivision']); // State
      add(data['postcode']); // PINCODE
      add(data['countryName']);

      final fullAddress = parts.join(', ');

      print("Full Address: $fullAddress");
      return fullAddress;
    }

    return null;
  }

  // WEB
  // static Future<String?> _getWebAddress(double lat, double lng) async {
  //   final url =
  //       'https://nominatim.openstreetmap.org/reverse'
  //       '?format=jsonv2&lat=$lat&lon=$lng';
  //
  //   final response = await http.get(
  //     Uri.parse(url),
  //     // headers: {
  //     //   'User-Agent': 'ayuu-trends-flutter-app',
  //     // },
  //   );
  //
  //   if (response.statusCode == 200) {
  //     final data = json.decode(response.body);
  //     return data['display_name'];
  //   }
  //   return null;
  // }

  // MOBILE
  static Future<String?> _getMobileAddress(double lat, double lng) async {
    final placemarks = await placemarkFromCoordinates(lat, lng);
    if (placemarks.isEmpty) return null;

    final p = placemarks.first;
    return [
      p.street,
      p.subLocality,
      p.locality,
      p.administrativeArea,
      p.postalCode,
      p.country,
    ].where((e) => e != null && e!.isNotEmpty).join(', ');
  }
}
