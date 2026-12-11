import 'package:flutter/foundation.dart';
String? _fixHost(String? url) {
  if (url == null || url.isEmpty) return null;
  if (defaultTargetPlatform != TargetPlatform.android) return url;
  return url
      .replaceFirst('://localhost', '://10.0.2.2')
      .replaceFirst('://127.0.0.1', '://10.0.2.2');
}

class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.imageUrl,
  });

  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? imageUrl;

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      imageUrl: _fixHost(json['image']?.toString()),
    );
  }
}

class AddressModel {
  const AddressModel({
    required this.id,
    required this.street,
    required this.city,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String street;
  final String city;
  final String? latitude;
  final String? longitude;

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: (json['id'] as num).toInt(),
      street: (json['street'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
    );
  }
}