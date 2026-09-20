import 'package:flutter/material.dart';
import '../app_theme.dart';

/// Full-screen loading placeholder shown while the first fetch is in progress.
class StationsLoadingState extends StatelessWidget {
  final double topPad;
  const StationsLoadingState({super.key, required this.topPad});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('loading'),
      color: context.bg,
      child: Padding(
        padding: EdgeInsets.only(top: topPad),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_gas_station,
                size: 56,
                color: const Color(0xFF3B82F6).withValues(alpha: 0.35),
              ),
              const SizedBox(height: 20),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Recherche des stations…',
                style: TextStyle(color: context.txtDim, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Guided empty state shown when no location is available yet.
class StationsEmptyState extends StatelessWidget {
  final double topPad;
  final VoidCallback onGeolocate;

  const StationsEmptyState({
    super.key,
    required this.topPad,
    required this.onGeolocate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('empty'),
      color: context.bg,
      child: Padding(
        padding: EdgeInsets.only(top: topPad),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_searching,
                    size: 52,
                    color: Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Trouvez les stations',
                  style: TextStyle(
                    color: context.txt,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Autorisez la localisation pour voir les prix des stations autour de vous en temps réel.',
                  style: TextStyle(
                    color: context.txtDim,
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                ElevatedButton.icon(
                  onPressed: onGeolocate,
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Me localiser'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
