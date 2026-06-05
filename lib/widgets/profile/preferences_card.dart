// lib/widgets/profile/preferences_card.dart
import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'section_card.dart';

// Per-mode accent colors
const _kDarkColor = Color(0xFF818CF8); // indigo-400
const _kLightColor = Color(0xFFFBBF24); // amber-400
const _kAutoColor = Color(0xFF34D399); // emerald-400

/// Carte unique préférences : thème + rayon du cache hors-ligne.
/// Fusionne l'ancienne paire AppearanceCard / OfflineCard.
class PreferencesCard extends StatelessWidget {
  const PreferencesCard({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
    required this.cacheRadiusKm,
    required this.onRadiusChanged,
  });

  final ThemeMode themeMode;
  final void Function(Set<ThemeMode>) onThemeChanged;
  final double cacheRadiusKm;
  final void Function(double?) onRadiusChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.tune_rounded,
      title: 'Préférences',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thème',
            style: TextStyle(fontSize: 12, color: context.txtDim),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: Row(
              children: [
                _ThemeOption(
                  icon: Icons.dark_mode,
                  label: 'Sombre',
                  color: _kDarkColor,
                  selected: themeMode == ThemeMode.dark,
                  onTap: () => onThemeChanged({ThemeMode.dark}),
                ),
                const SizedBox(width: 8),
                _ThemeOption(
                  icon: Icons.light_mode,
                  label: 'Clair',
                  color: _kLightColor,
                  selected: themeMode == ThemeMode.light,
                  onTap: () => onThemeChanged({ThemeMode.light}),
                ),
                const SizedBox(width: 8),
                _ThemeOption(
                  icon: Icons.brightness_auto,
                  label: 'Auto',
                  color: _kAutoColor,
                  selected: themeMode == ThemeMode.system,
                  onTap: () => onThemeChanged({ThemeMode.system}),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.cloud_off_outlined, size: 16, color: context.txtDim),
              const SizedBox(width: 8),
              Text(
                'Rayon du cache hors-ligne',
                style: TextStyle(fontSize: 12, color: context.txt),
              ),
              const Spacer(),
              DropdownButtonHideUnderline(
                child: DropdownButton<double>(
                  value: cacheRadiusKm,
                  isDense: true,
                  style: TextStyle(fontSize: 13, color: context.txt),
                  items: const [5, 10, 15, 25, 50]
                      .map((r) => DropdownMenuItem<double>(
                            value: r.toDouble(),
                            child: Text('$r km'),
                          ))
                      .toList(),
                  onChanged: onRadiusChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Un rayon plus petit accélère le chargement initial.',
            style: TextStyle(color: context.txtDim, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceBg =
        isDark ? const Color(0xFF0E1630) : const Color(0xFFF1F5F9);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color,
                      Color.lerp(color, Colors.black, 0.30)!,
                    ],
                  )
                : LinearGradient(colors: [surfaceBg, surfaceBg]),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : color.withAlpha(60),
              width: selected ? 1.5 : 1.0,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withAlpha(90),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? Colors.white : color.withAlpha(180),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : color.withAlpha(180),
                  letterSpacing: selected ? 0.3 : 0,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
