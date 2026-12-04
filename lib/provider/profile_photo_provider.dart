import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kProfilePhotoPrefix = 'customer_profile_photo_';

class ProfilePhotoController extends StateNotifier<Uint8List?> {
  ProfilePhotoController() : super(null) {
    loadForCurrentUser();
  }

  Future<String> _resolveKey([String? mobileOverride]) async {
    final prefs = await SharedPreferences.getInstance();
    final mobile = (mobileOverride ?? prefs.getString('Mobile') ?? '').trim();
    if (mobile.isEmpty) return '${_kProfilePhotoPrefix}default';
    return '$_kProfilePhotoPrefix$mobile';
  }

  Future<void> loadForCurrentUser([String? mobileOverride]) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await _resolveKey(mobileOverride);
      final encoded = prefs.getString(key);
      if (encoded != null && encoded.isNotEmpty) {
        state = base64Decode(encoded);
      } else {
        state = null;
      }
    } catch (_) {
      state = null;
    }
  }

  Future<void> savePhoto(Uint8List bytes, {String? mobileOverride}) async {
    state = bytes;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await _resolveKey(mobileOverride);
      await prefs.setString(key, base64Encode(bytes));
    } catch (_) {}
  }

  Future<void> removePhoto({String? mobileOverride}) async {
    state = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = await _resolveKey(mobileOverride);
      await prefs.remove(key);
    } catch (_) {}
  }

  void clearInMemory() {
    state = null;
  }

  /// Preserves saved customer profile photos across logout prefs.clear() if needed.
  static Map<String, String> snapshotSavedPhotos(SharedPreferences prefs) {
    final result = <String, String>{};
    for (final key in prefs.getKeys()) {
      if (key.startsWith(_kProfilePhotoPrefix)) {
        final val = prefs.getString(key);
        if (val != null && val.isNotEmpty) {
          result[key] = val;
        }
      }
    }
    return result;
  }

  static Future<void> restoreSavedPhotos(
    SharedPreferences prefs,
    Map<String, String> snapshot,
  ) async {
    for (final entry in snapshot.entries) {
      await prefs.setString(entry.key, entry.value);
    }
  }
}

final profilePhotoProvider =
    StateNotifierProvider<ProfilePhotoController, Uint8List?>(
      (ref) => ProfilePhotoController(),
    );

