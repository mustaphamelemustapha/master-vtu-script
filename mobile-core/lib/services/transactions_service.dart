import '../config.dart';
import 'api_client.dart';

class TransactionsService {
  TransactionsService({required this.token});

  final String token;

  ApiClient get _client => ApiClient(baseUrl: AppConfig.baseUrl, token: token);

  Future<List<dynamic>> getTransactions({bool forceRefresh = false}) async {
    if (forceRefresh) {
      ApiClient.invalidate('/transactions/me');
    }
    final data = await _client.get('/transactions/me', forceRefresh: forceRefresh);
    final dynamic list = data['data'] ?? data['transactions'] ?? data['items'] ?? data['results'];
    if (list is List) return list;
    return [];
  }

  static void invalidateCache() {
    ApiClient.invalidate('/transactions/me');
  }
}
