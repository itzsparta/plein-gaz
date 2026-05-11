import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';

/// Bloc en haut de la page profil : avatar, pseudo, barre de complétion, pays.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.pseudoCtrl,
    required this.completion,
    required this.country,
    required this.onCountryChanged,
  });

  final TextEditingController pseudoCtrl;
  final double completion;
  final String country;
  final void Function(String?) onCountryChanged;

  @override
  Widget build(BuildContext context) {
    final pseudo = pseudoCtrl.text.trim();
    final initial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : '?';
    final pct = (completion * 100).round();

    return Column(
      children: [
        const SizedBox(height: 8),
        _avatar(context, initial),
        const SizedBox(height: 12),
        _pseudoField(context),
        const SizedBox(height: 16),
        _completionBar(context, pct),
        const SizedBox(height: 4),
        Text(
          pct < 100
              ? 'Complétez votre profil pour de meilleures estimations'
              : 'Profil complet',
          style: TextStyle(fontSize: 11, color: context.txtDim),
        ),
        const SizedBox(height: 16),
        _countryRow(context),
      ],
    );
  }

  Widget _avatar(BuildContext context, String initial) {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: kBlue.withAlpha(30),
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: kBlue,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: kBlue,
            shape: BoxShape.circle,
            border: Border.all(color: context.bg, width: 2),
          ),
          child: const Icon(Icons.directions_car, size: 12, color: Colors.white),
        ),
      ],
    );
  }

  Widget _pseudoField(BuildContext context) {
    return TextField(
      controller: pseudoCtrl,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: context.txt,
      ),
      decoration: InputDecoration(
        hintText: 'Votre pseudo',
        hintStyle: TextStyle(color: context.txtFaint, fontSize: 20),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: kBlue, width: 2),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
      ),
    );
  }

  Widget _completionBar(BuildContext context, int pct) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: completion,
              minHeight: 6,
              backgroundColor: context.border,
              valueColor: AlwaysStoppedAnimation(
                completion < 0.5
                    ? kAmber
                    : completion < 0.9
                        ? kBlue
                        : kGreen,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$pct%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.txtMuted,
          ),
        ),
      ],
    );
  }

  Widget _countryRow(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: countries.containsKey(country) ? country : 'FR',
        decoration: const InputDecoration(
          labelText: 'Pays (données historiques)',
          prefixIcon: Icon(Icons.public, size: 20),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        isExpanded: true,
        items: countries.entries
            .map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text('${e.key} — ${e.value}'),
                ))
            .toList(),
        onChanged: (x) {
          HapticFeedback.selectionClick();
          onCountryChanged(x);
        },
      ),
    );
  }
}
