import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';

class CompactProfileHeader extends StatelessWidget {
  const CompactProfileHeader({
    super.key,
    required this.pseudoCtrl,
    required this.completion,
    required this.country,
    required this.onCountryChanged,
    required this.isAnonymous,
    required this.userEmail,
    required this.isPro,
  });

  final TextEditingController pseudoCtrl;
  final double completion;
  final String country;
  final void Function(String?) onCountryChanged;
  final bool isAnonymous;
  final String? userEmail;
  final bool isPro;

  @override
  Widget build(BuildContext context) {
    final pseudo = pseudoCtrl.text.trim();
    final initial = pseudo.isNotEmpty ? pseudo[0].toUpperCase() : '?';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeader(context, initial),
        _buildProgressBar(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, String initial) {
    return Container(
      color: context.card,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildAvatar(context, initial),
          const SizedBox(width: 12),
          Expanded(child: _buildInfo(context)),
        ],
      ),
    );
  }

  Widget _buildAvatar(BuildContext context, String initial) {
    return CircleAvatar(
      radius: 26,
      backgroundColor: kBlue.withValues(alpha: 0.2),
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: kBlue,
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildPseudoField(context),
        if (userEmail != null) ...[
          const SizedBox(height: 1),
          Text(
            userEmail!,
            style: TextStyle(fontSize: 12, color: context.txtDim),
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 3),
        _buildBadges(),
        const SizedBox(height: 3),
        _buildCountryRow(context),
      ],
    );
  }

  Widget _buildPseudoField(BuildContext context) {
    return TextField(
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
        suffixIconConstraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      ),
    );
  }

  Widget _buildBadges() {
    return Row(
      children: [
        if (!isAnonymous)
          _Badge(icon: Icons.check, label: 'Connecté', color: const Color(0xFF4ade80), bg: const Color(0x264ADE80))
        else
          _Badge(icon: Icons.person_outline, label: 'Anonyme', color: const Color(0xFF94a3b8), bg: const Color(0x1A94A3B8)),
        if (isPro) ...[
          const SizedBox(width: 4),
          _Badge(icon: Icons.star_rounded, label: 'Pro', color: const Color(0xFFfbbf24), bg: const Color(0x26FBBF24)),
        ],
      ],
    );
  }

  Widget _buildCountryRow(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: countries.containsKey(country) ? country : 'FR',
        isDense: true,
        style: TextStyle(fontSize: 12, color: context.txtDim),
        icon: Icon(Icons.arrow_drop_down, size: 14, color: context.txtDim),
        items: countries.entries
            .map((e) => DropdownMenuItem(
                  value: e.key,
                  child: Text('${e.key} — ${e.value}',
                      style: TextStyle(fontSize: 12, color: context.txt)),
                ))
            .toList(),
        onChanged: (x) {
          HapticFeedback.selectionClick();
          onCountryChanged(x);
        },
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    return LinearProgressIndicator(
      value: completion,
      minHeight: 3,
      backgroundColor: context.border,
      valueColor: const AlwaysStoppedAnimation(Color(0xFF22c55e)),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label, required this.color, required this.bg});
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
