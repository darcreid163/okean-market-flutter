// Океан.Маркет — мобильное приложение.
// Author: Андриянов Николай Геннадьевич. Сис-Админ Океан.
// Copyright: © Андриянов Николай Геннадьевич. Сис-Админ Океан.

import '../core/utils/json_read.dart';

class AddressData {
  const AddressData({
    this.firstName = '',
    this.lastName = '',
    this.company = '',
    this.address1 = '',
    this.address2 = '',
    this.city = '',
    this.state = '',
    this.postcode = '',
    this.country = 'RU',
    this.email = '',
    this.phone = '',
  });

  final String firstName;
  final String lastName;
  final String company;
  final String address1;
  final String address2;
  final String city;
  final String state;
  final String postcode;
  final String country;
  final String email;
  final String phone;

  factory AddressData.fromJson(Map<String, dynamic> json) => AddressData(
    firstName: readString(json['first_name']),
    lastName: readString(json['last_name']),
    company: readString(json['company']),
    address1: readString(json['address_1']),
    address2: readString(json['address_2']),
    city: readString(json['city']),
    state: readString(json['state']),
    postcode: readString(json['postcode']),
    country: readString(json['country'], 'RU'),
    email: readString(json['email']),
    phone: readString(json['phone']),
  );

  Map<String, dynamic> toJson({bool includeEmail = true}) {
    final data = <String, dynamic>{
      'first_name': firstName,
      'last_name': lastName,
      'company': company,
      'address_1': address1,
      'address_2': address2,
      'city': city,
      'state': state,
      'postcode': postcode,
      'country': country,
      'phone': phone,
    };
    if (includeEmail) data['email'] = email;
    return data;
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.email,
    this.firstName = '',
    this.lastName = '',
    this.avatar = '',
    this.customerType = 'retail',
    this.billing = const AddressData(),
    this.shipping = const AddressData(),
    this.favoriteCount = 0,
    this.b2b = const {},
  });

  final int id;
  final String displayName;
  final String email;
  final String firstName;
  final String lastName;
  final String avatar;
  final String customerType;
  final AddressData billing;
  final AddressData shipping;
  final int favoriteCount;
  final Map<String, dynamic> b2b;

  bool get isWholesale => customerType == 'wholesale';

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: readInt(json['id']),
    displayName: readString(json['display_name']),
    email: readString(json['email']),
    firstName: readString(json['first_name']),
    lastName: readString(json['last_name']),
    avatar: readString(json['avatar']),
    customerType: readString(json['customer_type'], 'retail'),
    billing: AddressData.fromJson(readMap(json['billing'])),
    shipping: AddressData.fromJson(readMap(json['shipping'])),
    favoriteCount: readInt(json['favorite_count']),
    b2b: readMap(json['b2b']),
  );
}
