// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/json_read.dart';

class DeliveryQuote {
  const DeliveryQuote({
    required this.found,
    required this.available,
    required this.matchedCity,
    required this.cost,
    this.routeTitle = '',
    this.routeDay = '',
    this.minimumOrder = 0,
    this.freeThreshold = 0,
    this.requiresConfirmation = true,
    this.message = '',
    this.summary = '',
  });

  final bool found;
  final bool available;
  final String matchedCity;
  final String routeTitle;
  final String routeDay;
  final double cost;
  final double minimumOrder;
  final double freeThreshold;
  final bool requiresConfirmation;
  final String message;
  final String summary;

  factory DeliveryQuote.fromJson(Map<String, dynamic> json) => DeliveryQuote(
    found: readBool(json['found']),
    available: readBool(json['available']),
    matchedCity: readString(json['matched_city']),
    routeTitle: readString(json['route_title']),
    routeDay: readString(json['route_day']),
    cost: readDouble(json['cost']),
    minimumOrder: readDouble(json['minimum_order']),
    freeThreshold: readDouble(json['free_threshold']),
    requiresConfirmation: readBool(json['requires_confirmation'], true),
    message: readString(json['message']),
    summary: readString(json['summary']),
  );
}

/// Only used for a failed lookup, never for a valid "not served" response.
double estimateThreshold(String city, {required bool failed}) {
  if (!failed || city.trim().toLowerCase() != 'тольятти') return 0;
  const amount = int.fromEnvironment('TOLYATTI_ESTIMATE', defaultValue: 3000);
  return amount.toDouble();
}
