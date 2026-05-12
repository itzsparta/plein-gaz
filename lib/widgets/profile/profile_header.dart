// lib/widgets/profile/profile_header.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';
import '../../models/user_profile.dart';

const _kIndigoBase = Color(0xFF6366f1);
const _kIndigoLink = Color(0xFF818cf8);

class ProfileHeroHeader extends StatelessWidget {
  const ProfileHeroHeader({
    super.key,
    required this.pseudoCtrl,
    required this.profile,
    required this.onCountryChanged,
    required this.isAnonymous,
    this.userEmail,
    required this.isPro,
    required this.onVehicleTap,
    required this.onUpgradeTap,
    required this.onSignInTap,
  });

  final TextEditingController pseudoCtrl;
  final UserProfile profile;
  final void Function(String?) onCountryChanged;
  final bool isAnonymous;
  final String? userEmail;
  final bool isPro;
  final VoidCallback onVehicleTap;
  final VoidCallback onUpgradeTap;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final pseudo = pseudoCtrl.text.trim();
    final initial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : '?';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? [const Color(0xFF1a3352), const Color(0xFF1e293b)]
        : [const Color(0xFFdbeafe), const Color(0xFFf1f5f9)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: const Alignment(-0.6, -1),
          end: const Alignment(0.6, 1),
          colors: gradientColors,
        ),
        border: Border(bottom: BorderSide(color: context.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _IdentityRow(
            initial: initial,
            pseudoCtrl: pseudoCtrl,
            userEmail: userEmail,
            country: profile.country,
            isAnonymous: isAnonymous,
            isPro: isPro,
            onCountryChanged: onCountryChanged,
          ),
          const SizedBox(height: 10),
          _CarStrip(profile: profile, onTap: onVehicleTap),
          if (!isPro) ...[
            const SizedBox(height: 8),
            _UpgradeBanner(onTap: onUpgradeTap),
          ],
          if (isAnonymous) ...[
            const SizedBox(height: 6),
            _AuthBanner(onTap: onSignInTap),
          ],
        ],
      ),
    );
  }
}

// ─── Identity row ────────────────────────────────────────────────────────────

class _IdentityRow extends StatelessWidget {
  const _IdentityRow({
    required this.initial,
    required this.pseudoCtrl,
    required this.userEmail,
    required this.country,
    required this.isAnonymous,
    required this.isPro,
    required this.onCountryChanged,
  });

  final String initial;
  final TextEditingController pseudoCtrl;
  final String? userEmail;
  final String country;
  final bool isAnonymous;
  final bool isPro;
  final void Function(String?) onCountryChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 23,
          backgroundColor: kBlue.withValues(alpha: 0.2),
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: kBlue,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pseudoCtrl,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.txt,
                ),
                decoration: InputDecoration(
                  hintText: 'Votre pseudo',
                  hintStyle: TextStyle(color: context.txtFaint, fontSize: 14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: kBlue, width: 1.5),
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: Icon(Icons.edit, size: 14, color: context.txtFaint),
                  suffixIconConstraints:
                      const BoxConstraints(minWidth: 24, minHeight: 24),
                ),
              ),
              if (userEmail != null) ...[
                const SizedBox(height: 2),
                Text(
                  userEmail!,
                  style: TextStyle(fontSize: 11, color: context.txtDim),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 3),
              _CountryRow(country: country, onChanged: onCountryChanged),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _StatusPill(isPro: isPro, isAnonymous: isAnonymous),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.isPro, required this.isAnonymous});
  final bool isPro;
  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    if (isPro) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: kAmber.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: kAmber.withValues(alpha: 0.35),
          ),
        ),
        child: const Text(
          '★ Pro',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: kAmber,
          ),
        ),
      );
    }
    if (!isAnonymous) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF94a3b8).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF94a3b8).withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        'Anonyme',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: context.txtDim,
        ),
      ),
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({required this.country, required this.onChanged});
  final String country;
  final void Function(String?) onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: countries.containsKey(country) ? country : 'FR',
        isDense: true,
        style: TextStyle(fontSize: 12, color: context.txtDim),
        icon: Icon(Icons.arrow_drop_down, size: 14, color: context.txtDim),
        items: countries.entries
            .map(
              (e) => DropdownMenuItem(
                value: e.key,
                child: Text(
                  '${e.key} — ${e.value}',
                  style: TextStyle(fontSize: 12, color: context.txt),
                ),
              ),
            )
            .toList(),
        onChanged: (x) {
          HapticFeedback.selectionClick();
          onChanged(x);
        },
      ),
    );
  }
}

// ─── Car strip ───────────────────────────────────────────────────────────────

class _CarStrip extends StatelessWidget {
  const _CarStrip({required this.profile, required this.onTap});
  final UserProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasVehicle = profile.marque != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : kBlue.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.09)
                : kBlue.withValues(alpha: 0.15),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.directions_car_outlined,
              size: 20,
              color: kBlue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: hasVehicle
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${profile.marque} ${profile.modele}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.txt,
                          ),
                        ),
                        Text(
                          '${profile.fuel} · ${profile.conso.toStringAsFixed(1)} L/100 · ${profile.annualKm.toStringAsFixed(0)} km/an',
                          style: TextStyle(
                            fontSize: 10,
                            color: context.txtDim,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Aucun véhicule — tap pour ajouter',
                      style: TextStyle(fontSize: 12, color: context.txtDim),
                    ),
            ),
            Text(
              hasVehicle ? 'changer ›' : '+ Ajouter ›',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: kBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Banners ─────────────────────────────────────────────────────────────────

class _UpgradeBanner extends StatelessWidget {
  const _UpgradeBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: kAmber.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: kAmber.withValues(alpha: 0.28),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          children: [
            const Icon(Icons.star_rounded, size: 18, color: kAmber),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Plein Gaz Pro',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: kAmber,
                    ),
                  ),
                  Text(
                    '1,99 €/mois · 14,99 €/an',
                    style: TextStyle(fontSize: 10, color: context.txtDim),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: kAmber.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: kAmber.withValues(alpha: 0.4),
                ),
              ),
              child: const Text(
                'Essayer',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: kAmber,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthBanner extends StatelessWidget {
  const _AuthBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _kIndigoBase.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _kIndigoBase.withValues(alpha: 0.22),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Sauvegarde multi-appareils désactivée',
                style: TextStyle(fontSize: 10, color: context.txtDim),
              ),
            ),
            const Text(
              'Se connecter →',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _kIndigoLink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
