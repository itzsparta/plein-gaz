// lib/providers/stations_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/user_profile.dart';
import '../services/stations_controller.dart';
import 'user_profile_provider.dart';

final stationsControllerProvider =
    ChangeNotifierProvider<StationsController>((ref) {
  final profile =
      ref.read(userProfileProvider).value ?? UserProfile.defaults();
  final ctrl = StationsController(profile);

  ref.listen<AsyncValue<UserProfile>>(userProfileProvider, (_, next) {
    next.whenData(ctrl.updateProfile);
  });

  return ctrl;
});
