// lib/providers/user_profile_provider.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';

final userProfileProvider =
    AsyncNotifierProvider<UserProfileNotifier, UserProfile>(
  UserProfileNotifier.new,
);

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(userProfileProvider).valueOrNull?.themeMode ??
      ThemeMode.dark;
});

class UserProfileNotifier extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() => UserProfile.load();

  Future<void> save(UserProfile profile) async {
    await profile.saveToPrefs();
    state = AsyncData(profile);
  }
}
