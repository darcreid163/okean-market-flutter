// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import 'package:flutter/foundation.dart';

import '../models/blog_post.dart';
import '../models/brand.dart';
import '../services/mobile_api_service.dart';

class DiscoveryController extends ChangeNotifier {
  DiscoveryController(this._api);
  final MobileApiService _api;

  List<Brand> brands = const [];
  List<BlogPostData> posts = const [];
  bool loadingBrands = false;
  bool loadingPosts = false;
  String? brandsError;
  String? postsError;

  Future<void> initialize() async {
    await Future.wait([loadBrands(), loadPosts()]);
  }

  Future<void> loadBrands() async {
    loadingBrands = true;
    brandsError = null;
    notifyListeners();
    try {
      brands = await _api.brands();
    } on Exception catch (error) {
      brandsError = error.toString();
      brands = const [];
    } finally {
      loadingBrands = false;
      notifyListeners();
    }
  }

  Future<void> loadPosts() async {
    loadingPosts = true;
    postsError = null;
    notifyListeners();
    try {
      posts = (await _api.blogPosts()).items;
    } on Exception catch (error) {
      postsError = error.toString();
      posts = const [];
    } finally {
      loadingPosts = false;
      notifyListeners();
    }
  }

  Future<BlogPostData> post(int id) => _api.blogPost(id);
}
