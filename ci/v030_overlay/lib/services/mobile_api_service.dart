// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/utils/json_read.dart';
import '../models/delivery_quote.dart';
import '../models/home_content.dart';
import '../models/manager_contact.dart';
import '../models/order.dart';
import '../models/pagination.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/user_profile.dart';

class PagedProducts {
  const PagedProducts({required this.items, required this.pagination});
  final List<Product> items;
  final Pagination pagination;
}

class PagedOrders {
  const PagedOrders({required this.items, required this.pagination});
  final List<OrderData> items;
  final Pagination pagination;
}

class LoginResult {
  const LoginResult({required this.token, required this.profile});
  final String token;
  final UserProfile profile;
}

class MobileApiService {
  MobileApiService(this._client);
  final ApiClient _client;

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse(AppConfig.mobileApiBase).resolve(path);
    if (query == null) return base;
    return base.replace(
      queryParameters: query.map((key, value) => MapEntry(key, '$value')),
    );
  }

  Future<HomeContent> home() async {
    final response = await _client.request(
      'GET',
      _uri('home'),
      includeAccessToken: false,
    );
    return HomeContent.fromJson(readMap(response.data));
  }

  Future<List<ProductCategory>> categories() async {
    final response = await _client.request('GET', _uri('catalog/categories'));
    return readList(readMap(response.data)['items'])
        .map((item) => ProductCategory.fromJson(readMap(item)))
        .toList(growable: false);
  }

  Future<PagedProducts> products({
    int page = 1,
    int perPage = AppConfig.catalogPageSize,
    String search = '',
    String category = '',
  }) async {
    final response = await _client.request(
      'GET',
      _uri('catalog/products', {
        'page': page,
        'per_page': perPage,
        if (search.isNotEmpty) 'search': search,
        if (category.isNotEmpty) 'category': category,
      }),
    );
    final map = readMap(response.data);
    return PagedProducts(
      items: readList(map['items'])
          .map((item) => Product.fromJson(readMap(item)))
          .toList(growable: false),
      pagination: Pagination.fromJson(readMap(map['pagination'])),
    );
  }

  Future<Product> product(int id) async {
    final response = await _client.request('GET', _uri('catalog/products/$id'));
    return Product.fromJson(readMap(response.data));
  }

  Future<LoginResult> login(String login, String password) async {
    final response = await _client.request(
      'POST',
      _uri('auth/login'),
      body: {
        'login': login,
        'password': password,
        'device_name': AppConfig.deviceName,
      },
      includeAccessToken: false,
    );
    final map = readMap(response.data);
    return LoginResult(
      token: readString(map['access_token']),
      profile: UserProfile.fromJson(readMap(map['user'])),
    );
  }

  Future<void> logout() async {
    await _client.request('POST', _uri('auth/logout'));
  }

  Future<UserProfile> me() async {
    final response = await _client.request('GET', _uri('account/me'));
    return UserProfile.fromJson(readMap(response.data));
  }

  Future<PagedOrders> orders({int page = 1}) async {
    final response = await _client.request(
      'GET',
      _uri('account/orders', {'page': page, 'per_page': 20}),
    );
    final map = readMap(response.data);
    return PagedOrders(
      items: readList(map['items'])
          .map((item) => OrderData.fromJson(readMap(item)))
          .toList(growable: false),
      pagination: Pagination.fromJson(readMap(map['pagination'])),
    );
  }

  Future<OrderData> order(int id) async {
    final response = await _client.request('GET', _uri('account/orders/$id'));
    return OrderData.fromJson(readMap(response.data));
  }

  Future<List<Product>> favorites() async {
    final response = await _client.request('GET', _uri('account/favorites'));
    return readList(readMap(response.data)['items'])
        .map((item) => Product.fromJson(readMap(item)))
        .toList(growable: false);
  }

  Future<void> addFavorite(int productId) async {
    await _client.request('POST', _uri('account/favorites/$productId'));
  }

  Future<void> removeFavorite(int productId) async {
    await _client.request('DELETE', _uri('account/favorites/$productId'));
  }

  Future<DeliveryQuote> delivery(String city, double subtotal) async {
    final response = await _client.request(
      'GET',
      _uri('delivery/lookup', {'city': city, 'subtotal': subtotal}),
    );
    return DeliveryQuote.fromJson(readMap(response.data));
  }

  Future<List<ManagerContact>> managers() async {
    final response = await _client.request('GET', _uri('contacts/managers'));
    return readList(readMap(response.data)['items'])
        .map((item) => ManagerContact.fromJson(readMap(item)))
        .toList(growable: false);
  }
}
