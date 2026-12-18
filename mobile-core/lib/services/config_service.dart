import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'api_client.dart';

class ConfigService {
  static Future<Map<String, dynamic>> fetchAppConfig() async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/auth/app-config');
      final response = await http.get(url, headers: {
        'X-App-Brand': BrandConfig.current.prefixName,
      }).timeout(const Duration(seconds: 35));
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(response.statusCode, 'Failed to load app config');
      }
    } catch (e) {
      // Return a safe default to not break the app entirely if network is down
      // but log it for debugging.
      return {
        "min_app_version": "1.0.0",
        "play_store_url": "https://play.google.com/store/apps",
        "app_store_url": "https://apps.apple.com/us/app"
      };
    }
  }

  static const String _masterFeatureBaseUrl = String.fromEnvironment(
    'MASTER_FEATURE_URL',
    defaultValue: 'https://api.meledata.ng/api/v1',
  );

  static Future<BrandFeatures?> fetchRemoteFeatures() async {
    try {
      final brandKey = Uri.encodeComponent(BrandConfig.current.prefixName);
      final url = Uri.parse('$_masterFeatureBaseUrl/app-config?brand=$brandKey');
      final response = await http.get(url, headers: {
        'X-App-Brand': BrandConfig.current.prefixName,
      }).timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['features'] is Map<String, dynamic>) {
          return BrandFeatures.fromJson(
            decoded['features'] as Map<String, dynamic>,
            fallback: BrandConfig.current.features,
          );
        }
      }
    } catch (_) {
      // Keep cached or compile-time BrandConfig.current.features
    }
    return null;
  }
}
