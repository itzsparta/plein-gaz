import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'secrets.dart';

const _proEntitlementId = 'pro';

class PurchaseService {
  /// Configure RevenueCat. [userId] is optional — omit for anonymous session.
  /// Must be called once at app startup, before any other Purchases calls.
  Future<void> configure(String? userId) async {
    final apiKey = (!kIsWeb && Platform.isIOS)
        ? Secrets.revenueCatIos
        : Secrets.revenueCatAndroid;
    final config = PurchasesConfiguration(apiKey);
    if (userId != null) config.appUserID = userId;
    await Purchases.configure(config);
  }

  /// Stream that emits `true` when the user has an active "pro" entitlement,
  /// `false` otherwise. Uses [Purchases.addCustomerInfoUpdateListener].
  Stream<bool> get proStatusStream {
    late StreamController<bool> controller;
    CustomerInfoUpdateListener? listener;

    controller = StreamController<bool>.broadcast(
      onListen: () {
        listener = (CustomerInfo info) {
          controller.add(_isPro(info));
        };
        Purchases.addCustomerInfoUpdateListener(listener!);
        // The listener only fires on *changes*. Push the current status now,
        // otherwise the stream stays empty at startup and an already-Pro user
        // is treated as Free until they make a fresh purchase in-session.
        Purchases.getCustomerInfo().then(
          (info) {
            if (!controller.isClosed) controller.add(_isPro(info));
          },
          onError: (_) {
            if (!controller.isClosed) controller.add(false);
          },
        );
      },
      onCancel: () {
        if (listener != null) {
          Purchases.removeCustomerInfoUpdateListener(listener!);
          listener = null;
        }
        controller.close();
      },
    );

    return controller.stream;
  }

  /// One-shot check: returns `true` if the user currently has the pro entitlement.
  Future<bool> get isPro async {
    try {
      final info = await Purchases.getCustomerInfo();
      return _isPro(info);
    } catch (_) {
      return false;
    }
  }

  /// Fetches available offerings from RevenueCat.
  /// Throws [PurchasesException] on error.
  Future<Offerings> getOfferings() => Purchases.getOfferings();

  /// Purchases the given [package]. Returns the updated [CustomerInfo].
  /// Throws [PlatformException] on failure (caller should catch and check
  /// [PurchasesErrorHelper.getErrorCode]).
  Future<CustomerInfo> purchase(Package package) async {
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return result.customerInfo;
  }

  /// Restores previous purchases and returns the updated [CustomerInfo].
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  /// Logs in with the given Firebase UID (call after sign-in / account linking).
  Future<void> logIn(String userId) async {
    await Purchases.logIn(userId);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  bool _isPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(_proEntitlementId);
}
