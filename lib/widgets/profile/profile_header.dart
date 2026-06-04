// lib/widgets/profile/profile_header.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';
import '../../models/user_profile.dart';

class ProfileHeroHeader extends StatelessWidget {
  const ProfileHeroHeader({
    super.key,
    required this.pseudoCtrl,
    required this.profile,
    required this.onCountryChanged,
    required this.isAnonymous,
    this.userEmail,
    required this.isPro,
    required this.onUpgradeTap,
    required this.onSignInTap,
  });

  final TextEditingController pseudoCtrl;
  final UserProfile profile;
  final void Function(String?) onCountryChanged;
  final bool isAnonymous;
  final String? userEmail;
  final bool isPro;
  final VoidCallback onUpgradeTap;
  final VoidCallback onSignInTap;

  @override
  Widget build(BuildContext context) {
    final pseudo = pseudoCtrl.text.trim();
    final initial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : '?';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? [const Color(0xFF172032), const Color(0xFF1e293b)]
        : [const Color(0xFFdbeafe), const Color(0xFFf1f5f9)];

    final lineColor = isPro
        ? kGreen
        : (!isAnonymous ? kBlue : const Color(0xFF475569));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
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
        ),
        Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [lineColor, lineColor.withValues(alpha: 0.15)],
            ),
          ),
        ),
      ],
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
          radius: 24,
          backgroundColor: kBlue.withValues(alpha: 0.18),
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 20,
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
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.txt,
                ),
                decoration: InputDecoration(
                  hintText: 'Votre pseudo',
                  hintStyle: TextStyle(color: context.txtFaint, fontSize: 15),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: kBlue, width: 1.5),
                  ),
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                  suffixIcon: Icon(Icons.edit, size: 13, color: context.txtFaint),
                  suffixIconConstraints:
                      const BoxConstraints(minWidth: 22, minHeight: 22),
                ),
              ),
              if (userEmail != null) ...[
                const SizedBox(height: 2),
                Text(
                  userEmail!,
                  style: TextStyle(fontSize: 12, color: context.txtDim),
                  overflow: TextOverflow.ellipsis,
                ),
              ] else if (isAnonymous) ...[
                const SizedBox(height: 2),
                Text(
                  'Non connecté',
                  style: TextStyle(fontSize: 12, color: context.txtDim),
                ),
              ],
              const SizedBox(height: 3),
              _CountryRow(country: country, onChanged: onCountryChanged),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _StatusBadges(isPro: isPro, isAnonymous: isAnonymous),
      ],
    );
  }
}

class _StatusBadges extends StatelessWidget {
  const _StatusBadges({required this.isPro, required this.isAnonymous});
  final bool isPro;
  final bool isAnonymous;

  @override
  Widget build(BuildContext context) {
    if (isAnonymous) {
      return _pill(
        context,
        label: 'Anonyme',
        icon: Icons.no_accounts_outlined,
        bg: const Color(0xFF94a3b8).withValues(alpha: 0.12),
        border: const Color(0xFF94a3b8).withValues(alpha: 0.25),
        color: context.txtDim,
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pill(
          context,
          label: 'Connecté',
          icon: Icons.check_circle_outline,
          bg: kGreen.withValues(alpha: 0.12),
          border: kGreen.withValues(alpha: 0.3),
          color: kGreen,
        ),
        if (isPro) ...[
          const SizedBox(width: 6),
          _pill(
            context,
            label: 'Pro',
            icon: Icons.star_rounded,
            bg: kAmber.withValues(alpha: 0.15),
            border: kAmber.withValues(alpha: 0.35),
            color: kAmber,
          ),
        ],
      ],
    );
  }

  Widget _pill(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color bg,
    required Color border,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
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
          color: kAmber.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kAmber.withValues(alpha: 0.25)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 9, 9, 9),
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
                    'Passer à Pro',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: kAmber,
                    ),
                  ),
                  Text(
                    '1,99 €/mois · 14,99 €/an',
                    style: TextStyle(fontSize: 12, color: context.txtDim),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: kAmber,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Upgrade',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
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
          color: kBlue.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kBlue.withValues(alpha: 0.2)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Sauvegarde multi-appareils désactivée',
                style: TextStyle(fontSize: 12, color: context.txtDim),
              ),
            ),
            Text(
              'Se connecter →',
              style: TextStyle(
                fontSize: 12,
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
