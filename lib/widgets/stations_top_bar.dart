// lib/widgets/stations_top_bar.dart
import 'package:flutter/material.dart';

import '../app_theme.dart';
import 'address_search_bar.dart';

class StationsTopBar extends StatelessWidget {
  final TextEditingController searchCtrl;
  final FocusNode searchFocus;
  final String? searchLabel;
  final String? searchError;
  final bool geolocating;
  final bool searching;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClearSearch;
  final VoidCallback onGeolocate;
  final VoidCallback onSimuTap;
  final VoidCallback onTripPlannerTap;

  const StationsTopBar({
    super.key,
    required this.searchCtrl,
    required this.searchFocus,
    required this.searchLabel,
    required this.onSubmit,
    required this.onClearSearch,
    required this.onGeolocate,
    required this.onSimuTap,
    required this.onTripPlannerTap,
    this.geolocating = false,
    this.searching = false,
    this.searchError,
  });

  static const double _buttonsWidth = 104; // 48 * 2 + 8 gap
  static const double _fieldGap = 8;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          AddressSearchBar(
            controller: searchCtrl,
            focusNode: searchFocus,
            searchLabel: searchLabel,
            searchError: searchError,
            geolocating: geolocating,
            searching: searching,
            onSubmit: onSubmit,
            onClear: onClearSearch,
            onGeolocate: onGeolocate,
            fieldRightInset: _buttonsWidth + _fieldGap,
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SquareButton(
                  onTap: onTripPlannerTap,
                  gradient: const LinearGradient(
                    colors: [kGreen, kCyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  iconColor: Colors.white,
                  icon: Icons.route_rounded,
                  tooltip: 'Trip Planner',
                ),
                const SizedBox(width: 8),
                _SquareButton(
                  onTap: onSimuTap,
                  gradient: const LinearGradient(
                    colors: [kBlue, kCyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  iconColor: Colors.white,
                  icon: Icons.calculate_rounded,
                  tooltip: 'Simulateur',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  final VoidCallback onTap;
  final Gradient? gradient;
  final Color iconColor;
  final IconData icon;
  final String? tooltip;
  const _SquareButton({
    required this.onTap,
    required this.icon,
    required this.iconColor,
    this.gradient,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final child = Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: Ink(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: gradient != null
                  ? [
                      BoxShadow(
                        color: kBlue.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Center(child: Icon(icon, size: 20, color: iconColor)),
            ),
          ),
        ),
      ],
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: child) : child;
  }
}

