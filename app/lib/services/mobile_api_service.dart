// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/utils/json_read.dart';
import '../models/app_runtime.dart';
import '../models/assistant_data.dart';
import '../models/blog_post.dart';
import '../models/brand.dart';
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

class PagedBlogPosts {
  const PagedBlogPosts({required this.items, required this.pagination});
  final List<BlogPostData> items;
  final Pagination pagination;
}

class LoginResult {
  const LoginResult({required this.token, required this.profile});
  final String token;
  final UserProfile profile;
}

class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String password;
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

  Future<AppRuntimeConfig> bootstrap() async {
    final response = await _client.request('GET', _uri('bootstrap'));
    return AppRuntimeConfig.fromJson(readMap(response.data));
  }

  Future<HomeContent> home() async {
    final response = await _client.request('GET', _uri('home'));
    return HomeContent.fromJson(readMap(response.data));
  }

  Future<List<ProductCategory>> categories() async {
    Exception? primaryError;
    try {
      final response = await _client.request(
        'GET',
        _uri('catalog/categories', {'hide_empty': false}),
      );
      final map = readMap(response.data);
      final items = readList(map['items'])
          .map((item) => ProductCategory.fromJson(readMap(item)))
          .where((item) => item.id > 0 && item.name.isNotEmpty)
          .toList(growable: false);
      if (items.isNotEmpty) return items;
    } on Exception catch (error) {
      primaryError = error;
    }

    // Резервный источник: публичный WooCommerce Store API. Он позволяет
    // показывать категории даже при конфликте кеша или временной ошибке
    // пользовательского маршрута Mobile API.
    try {
      final storeUri = Uri.parse(AppConfig.storeApiBase)
          .resolve('products/categories')
          .replace(
            queryParameters: const {'hide_empty': 'false', 'per_page': '100'},
          );
      final response = await _client.request(
        'GET',
        storeUri,
        includeAccessToken: false,
      );
      final raw = response.data is List
          ? readList(response.data)
          : readList(readMap(response.data)['items']);
      final items = raw
          .map((item) => ProductCategory.fromJson(readMap(item)))
          .where((item) => item.id > 0 && item.name.isNotEmpty)
          .toList(growable: false);
      if (items.isNotEmpty) return items;
    } on Exception catch (fallbackError) {
      throw Exception(
        'Не удалось загрузить категории. Mobile API: '
        '${primaryError ?? 'пустой ответ'}. WooCommerce: $fallbackError',
      );
    }

    if (primaryError != null) throw primaryError;
    return const <ProductCategory>[];
  }

  Future<List<Brand>> brands() async {
    final response = await _client.request('GET', _uri('catalog/brands'));
    return readList(readMap(response.data)['items'])
        .map((item) => Brand.fromJson(readMap(item)))
        .where((item) => item.name.isNotEmpty)
        .toList(growable: false);
  }

  Future<PagedProducts> products({
    int page = 1,
    int perPage = AppConfig.catalogPageSize,
    String search = '',
    String category = '',
    String brand = '',
  }) async {
    final response = await _client.request(
      'GET',
      _uri('catalog/products', {
        'page': page,
        'per_page': perPage,
        if (search.isNotEmpty) 'search': search,
        if (category.isNotEmpty) 'category': category,
        if (brand.isNotEmpty) 'brand': brand,
      }),
    );
    final map = readMap(response.data);
    return PagedProducts(
      items: readList(
        map['items'],
      ).map((item) => Product.fromJson(readMap(item))).toList(growable: false),
      pagination: Pagination.fromJson(readMap(map['pagination'])),
    );
  }

  Future<int?> findCode(String code) async {
    final response = await _client.request(
      'GET',
      _uri('catalog/products', {'sku': code, 'per_page': 5}),
    );
    final ids = readList(readMap(response.data)['items'])
        .map(readMap)
        .where((p) => p['sku'] == code || p['global_unique_id'] == code)
        .map((p) => readInt(p['id']))
        .where((id) => id > 0)
        .toSet();
    if (ids.length == 1) return ids.single;
    if (!RegExp(r'^\d{8,14}$').hasMatch(code)) return null;
    final uri = Uri.parse(AppConfig.storeApiBase)
        .resolve('products')
        .replace(queryParameters: {'search': code, 'per_page': '10'});
    final store = await _client.request('GET', uri, includeAccessToken: false);
    final matches = readList(store.data)
        .map(readMap)
        .where((p) => p['global_unique_id'] == code || p['sku'] == code)
        .map((p) => readInt(p['id']))
        .where((id) => id > 0)
        .toSet();
    return matches.length == 1 ? matches.single : null;
  }

  Future<Product> product(int id) async {
    final response = await _client.request('GET', _uri('catalog/products/$id'));
    return Product.fromJson(readMap(response.data));
  }

  Future<PagedBlogPosts> blogPosts({
    int page = 1,
    int perPage = 12,
    String search = '',
  }) async {
    final response = await _client.request(
      'GET',
      _uri('content/posts', {
        'page': page,
        'per_page': perPage,
        if (search.isNotEmpty) 'search': search,
      }),
    );
    final map = readMap(response.data);
    return PagedBlogPosts(
      items: readList(map['items'])
          .map((item) => BlogPostData.fromJson(readMap(item)))
          .toList(growable: false),
      pagination: Pagination.fromJson(readMap(map['pagination'])),
    );
  }

  Future<BlogPostData> blogPost(int id) async {
    final response = await _client.request('GET', _uri('content/posts/$id'));
    return BlogPostData.fromJson(readMap(response.data));
  }

  Future<AssistantResponseData> assistantChat({
    required String message,
    required List<AssistantHistoryItem> history,
    String sessionId = '',
  }) async {
    final response = await _client.request(
      'POST',
      _uri('assistant/chat'),
      body: {
        'message': message,
        'history': history.map((item) => item.toJson()).toList(growable: false),
        if (sessionId.isNotEmpty) 'session_id': sessionId,
      },
    );
    return AssistantResponseData.fromJson(readMap(response.data));
  }

  Future<Map<String, dynamic>> assistantConfig() async {
    final response = await _client.request('GET', _uri('assistant/config'));
    return readMap(response.data);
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

  Future<LoginResult> register(RegisterRequest request) async {
    final response = await _client.request(
      'POST',
      _uri('auth/register'),
      body: {
        'first_name': request.firstName,
        'last_name': request.lastName,
        'email': request.email,
        'phone': request.phone,
        'password': request.password,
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

  Future<void> requestPasswordReset(String login) async {
    await _client.request(
      'POST',
      _uri('auth/forgot-password'),
      body: {'login': login},
      includeAccessToken: false,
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
    return readList(
      readMap(response.data)['items'],
    ).map((item) => Product.fromJson(readMap(item))).toList(growable: false);
  }

  Future<void> addFavorite(int productId) async {
    await _client.request('POST', _uri('account/favorites/$productId'));
  }

  Future<void> removeFavorite(int productId) async {
    await _client.request('DELETE', _uri('account/favorites/$productId'));
  }

  Future<List<ManagerContact>> managers() async {
    final response = await _client.request('GET', _uri('contacts/managers'));
    return readList(readMap(response.data)['items'])
        .map((item) => ManagerContact.fromJson(readMap(item)))
        .toList(growable: false);
  }
}
