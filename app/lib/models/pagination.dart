// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/json_read.dart';

class Pagination {
  const Pagination({
    this.page = 1,
    this.perPage = 20,
    this.total = 0,
    this.totalPages = 1,
  });

  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    page: readInt(json['page'], 1),
    perPage: readInt(json['per_page'], 20),
    total: readInt(json['total']),
    totalPages: readInt(json['total_pages'], 1),
  );
}
