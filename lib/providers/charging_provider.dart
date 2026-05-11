// lib/providers/charging_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/charging_controller.dart';

final chargingControllerProvider =
    ChangeNotifierProvider<ChargingController>((_) => ChargingController());
