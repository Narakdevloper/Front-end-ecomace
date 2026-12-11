import 'dart:io';

import 'package:dio/dio.dart';
import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/models/profile_model.dart';
import 'package:ecomace_app/providers/auth/user_scoped_state.dart';
import 'package:flutter/foundation.dart';

class ProfileProvider extends ChangeNotifier with UserScopedState {
  ProfileProvider(this._api);

  // IMPORTANT: this must be the SAME ApiClient instance that AuthProvider
  // uses, because the login token is stored inside it.
  final ApiClient _api;

  ProfileModel? _profile;
  List<AddressModel> _addresses = [];

  bool _isLoading = false;
  bool _isLoadingAddresses = false;
  bool _isSaving = false;
  bool _attempted = false;
  String? _errorMessage;

  ProfileModel? get profile => _profile;
  List<AddressModel> get addresses => List.unmodifiable(_addresses);
  bool get isLoading => _isLoading;
  bool get isLoadingAddresses => _isLoadingAddresses;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  /// True until the first profile fetch has been tried after login.
  bool get shouldLoad => !_attempted && !_isLoading;

  void clearError() {
    _errorMessage = null;
  }

  // Wiped automatically on login / logout / account switch
  // (see UserScopedState). Profile loads lazily when the tab opens.
  @override
  void resetUserData() {
    _profile = null;
    _addresses = [];
    _isLoading = false;
    _isLoadingAddresses = false;
    _isSaving = false;
    _attempted = false;
    _errorMessage = null;
  }

  /// Manual reset (kept for existing callers such as the logout button).
  void clear() {
    resetUserData();
    notifyListeners();
  }

  // Turns Laravel / Dio errors into one readable message.
  String _messageFrom(Object e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final first = errors.values.first;
          if (first is List && first.isNotEmpty) return first.first.toString();
        }
        if (data['message'] != null) return data['message'].toString();
      }
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Cannot reach the server. Check your connection.';
      }
    }
    return 'Something went wrong';
  }

  // ───────────── Profile ─────────────

  Future<void> fetchProfile() async {
    if (_isLoading) return;
    _attempted = true;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.dio.get('profile');
      _profile = ProfileModel.fromJson(
        Map<String, dynamic>.from(res.data['user'] as Map),
      );
    } catch (e) {
      _errorMessage = _messageFrom(e);
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String name,
    String? phone,
    File? image,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final form = FormData.fromMap({
        'name': name,
        'phone': phone ?? '',
        if (image != null)
          'image': await MultipartFile.fromFile(
            image.path,
            filename: image.path.split(Platform.pathSeparator).last,
          ),
      });

      final res = await _api.dio.post('profile', data: form);
      _profile = ProfileModel.fromJson(
        Map<String, dynamic>.from(res.data['user'] as Map),
      );

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }

  // ───────────── Addresses ─────────────

  Future<void> fetchAddresses() async {
    _isLoadingAddresses = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.dio.get('addresses');
      final list = res.data as List;
      _addresses = list
          .map(
            (e) => AddressModel.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (e) {
      _errorMessage = _messageFrom(e);
    }

    _isLoadingAddresses = false;
    notifyListeners();
  }

  Future<bool> addAddress({
    required String street,
    required String city,
    String? latitude,
    String? longitude,
  }) async {
    _errorMessage = null;
    try {
      final res = await _api.dio.post(
        'addresses',
        data: {
          'street': street,
          'city': city,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
        },
      );
      _addresses.insert(
        0,
        AddressModel.fromJson(Map<String, dynamic>.from(res.data as Map)),
      );
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAddress(
    int id, {
    required String street,
    required String city,
  }) async {
    _errorMessage = null;
    try {
      final res = await _api.dio.put(
        'addresses/$id',
        data: {'street': street, 'city': city},
      );
      final updated = AddressModel.fromJson(
        Map<String, dynamic>.from(res.data as Map),
      );
      final i = _addresses.indexWhere((a) => a.id == id);
      if (i != -1) _addresses[i] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAddress(int id) async {
    _errorMessage = null;
    try {
      await _api.dio.delete('addresses/$id');
      _addresses.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = _messageFrom(e);
      notifyListeners();
      return false;
    }
  }
}
