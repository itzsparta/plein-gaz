import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'section_card.dart';

/// Strips the model-name prefix from a version string so the dropdown only
/// shows the distinctive part (engine / power / fuel).
///
/// "Clio 1.0 SCe (75ch) (SP95)"  with modele "Clio"  → "1.0 SCe (75ch) (SP95)"
/// "159 1750 Tbi (200ch) (SP95)" with modele "159"   → "1750 Tbi (200ch) (SP95)"
String _stripModelPrefix(String version, String? modele) {
  if (modele == null || modele.isEmpty) return version;
  final prefix = modele.trim();
  if (version.toLowerCase().startsWith('${prefix.toLowerCase()} ')) {
    return version.substring(prefix.length + 1).trim();
  }
  return version;
}

/// Carte de sélection du véhicule avec stepper Marque → Modèle → Motorisation.
/// Les trois champs sont des menus filtrables (saisie libre pour chercher).
class VehicleCard extends StatefulWidget {
  const VehicleCard({
    super.key,
    required this.marques,
    required this.modeles,
    required this.versions,
    required this.selectedMarque,
    required this.selectedModele,
    required this.selectedVersion,
    required this.onMarqueChanged,
    required this.onModeleChanged,
    required this.onVersionChanged,
  });

  final List<String> marques;
  final List<String> modeles;
  final List<String> versions;
  final String? selectedMarque;
  final String? selectedModele;
  final String? selectedVersion;
  final void Function(String?) onMarqueChanged;
  final void Function(String?) onModeleChanged;
  final void Function(String?) onVersionChanged;

  @override
  State<VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends State<VehicleCard> {
  late final TextEditingController _marqueCtrl;
  late final TextEditingController _modeleCtrl;
  late final TextEditingController _versionCtrl;
  late final FocusNode _marqueFocus;
  late final FocusNode _modeleFocus;
  late final FocusNode _versionFocus;

  @override
  void initState() {
    super.initState();
    _marqueCtrl = TextEditingController(text: widget.selectedMarque ?? '');
    _modeleCtrl = TextEditingController(text: widget.selectedModele ?? '');
    _versionCtrl = TextEditingController(
      text: _stripModelPrefix(widget.selectedVersion ?? '', widget.selectedModele),
    );
    _marqueFocus = FocusNode()..addListener(_onMarqueFocusLost);
    _modeleFocus = FocusNode()..addListener(_onModeleFocusLost);
    _versionFocus = FocusNode()..addListener(_onVersionFocusLost);
  }

  @override
  void didUpdateWidget(VehicleCard old) {
    super.didUpdateWidget(old);
    if (widget.selectedMarque != old.selectedMarque) {
      _marqueCtrl.text = widget.selectedMarque ?? '';
    }
    if (widget.selectedModele != old.selectedModele) {
      _modeleCtrl.text = widget.selectedModele ?? '';
    }
    if (widget.selectedVersion != old.selectedVersion) {
      _versionCtrl.text =
          _stripModelPrefix(widget.selectedVersion ?? '', widget.selectedModele);
    }
  }

  @override
  void dispose() {
    _marqueFocus.removeListener(_onMarqueFocusLost);
    _modeleFocus.removeListener(_onModeleFocusLost);
    _versionFocus.removeListener(_onVersionFocusLost);
    _marqueCtrl.dispose();
    _modeleCtrl.dispose();
    _versionCtrl.dispose();
    _marqueFocus.dispose();
    _modeleFocus.dispose();
    _versionFocus.dispose();
    super.dispose();
  }

  // Clear selection when user empties the field and moves away.
  void _onMarqueFocusLost() {
    if (!_marqueFocus.hasFocus && _marqueCtrl.text.isEmpty && widget.selectedMarque != null) {
      widget.onMarqueChanged(null);
    } else if (!_marqueFocus.hasFocus && _marqueCtrl.text != (widget.selectedMarque ?? '')) {
      // User typed something that didn't match any entry — restore previous value.
      _marqueCtrl.text = widget.selectedMarque ?? '';
    }
  }

  void _onModeleFocusLost() {
    if (!_modeleFocus.hasFocus && _modeleCtrl.text.isEmpty && widget.selectedModele != null) {
      widget.onModeleChanged(null);
    } else if (!_modeleFocus.hasFocus && _modeleCtrl.text != (widget.selectedModele ?? '')) {
      _modeleCtrl.text = widget.selectedModele ?? '';
    }
  }

  void _onVersionFocusLost() {
    final currentDisplay =
        _stripModelPrefix(widget.selectedVersion ?? '', widget.selectedModele);
    if (!_versionFocus.hasFocus && _versionCtrl.text.isEmpty && widget.selectedVersion != null) {
      widget.onVersionChanged(null);
    } else if (!_versionFocus.hasFocus && _versionCtrl.text != currentDisplay) {
      _versionCtrl.text = currentDisplay;
    }
  }

  @override
  Widget build(BuildContext context) {
    final step1Done = widget.selectedMarque != null;
    final step2Done = widget.selectedModele != null;
    final step3Done = widget.selectedVersion != null;

    return SectionCard(
      icon: Icons.directions_car_outlined,
      title: 'Mon véhicule',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepper(context, step1Done, step2Done, step3Done),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Column(
              children: [
                _searchableDropdown(
                  context,
                  key: const ValueKey('marque'),
                  width: w,
                  controller: _marqueCtrl,
                  focusNode: _marqueFocus,
                  label: 'Marque',
                  enabled: true,
                  selectedValue: widget.selectedMarque,
                  entries: widget.marques
                      .map((m) => DropdownMenuEntry(value: m, label: m))
                      .toList(),
                  onSelected: widget.onMarqueChanged,
                  onClear: step1Done ? () => widget.onMarqueChanged(null) : null,
                ),
                const SizedBox(height: 12),
                _searchableDropdown(
                  context,
                  key: ValueKey('modele_${widget.selectedMarque}'),
                  width: w,
                  controller: _modeleCtrl,
                  focusNode: _modeleFocus,
                  label: 'Modèle',
                  enabled: step1Done,
                  hintText: step1Done ? null : 'Sélectionnez d\'abord une marque',
                  selectedValue: widget.selectedModele,
                  entries: widget.modeles
                      .map((m) => DropdownMenuEntry(value: m, label: m))
                      .toList(),
                  onSelected: widget.onModeleChanged,
                  onClear: step2Done ? () => widget.onModeleChanged(null) : null,
                ),
                const SizedBox(height: 12),
                _searchableDropdown(
                  context,
                  key: ValueKey('version_${widget.selectedMarque}_${widget.selectedModele}'),
                  width: w,
                  controller: _versionCtrl,
                  focusNode: _versionFocus,
                  label: 'Motorisation',
                  enabled: step2Done,
                  hintText: step2Done ? null : 'Sélectionnez d\'abord un modèle',
                  selectedValue: widget.selectedVersion,
                  entries: widget.versions
                      .map((v) => DropdownMenuEntry(
                            value: v,
                            label: _stripModelPrefix(v, widget.selectedModele),
                          ))
                      .toList(),
                  onSelected: widget.onVersionChanged,
                  onClear: step3Done ? () => widget.onVersionChanged(null) : null,
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _searchableDropdown(
    BuildContext context, {
    required Key key,
    required double width,
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required bool enabled,
    String? hintText,
    required String? selectedValue,
    required List<DropdownMenuEntry<String>> entries,
    required void Function(String?) onSelected,
    VoidCallback? onClear,
  }) {
    return DropdownMenu<String>(
      key: key,
      width: width,
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      enableFilter: true,
      enableSearch: true,
      label: Text(label),
      hintText: hintText,
      requestFocusOnTap: true,
      trailingIcon: onClear != null
          ? IconButton(
              icon: const Icon(Icons.clear, size: 18),
              tooltip: 'Effacer',
              onPressed: onClear,
            )
          : const Icon(Icons.arrow_drop_down),
      selectedTrailingIcon: onClear != null
          ? IconButton(
              icon: const Icon(Icons.clear, size: 18),
              tooltip: 'Effacer',
              onPressed: onClear,
            )
          : const Icon(Icons.arrow_drop_up),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: context.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: context.border),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: context.border.withAlpha(80)),
        ),
        filled: !enabled,
        fillColor: enabled ? null : context.field,
        hintStyle: TextStyle(fontSize: 13, color: context.txtFaint),
        labelStyle: TextStyle(color: enabled ? context.txtMuted : context.txtFaint),
      ),
      dropdownMenuEntries: entries,
      onSelected: onSelected,
    );
  }

  Widget _stepper(BuildContext context, bool step1, bool step2, bool step3) {
    return Row(
      children: [
        _stepDot(context, done: step1, label: 'Marque'),
        _stepLine(context, active: step1),
        _stepDot(context, done: step2, label: 'Modèle', locked: !step1),
        _stepLine(context, active: step2),
        _stepDot(context, done: step3, label: 'Moteur', locked: !step2),
      ],
    );
  }

  Widget _stepDot(
    BuildContext context, {
    required bool done,
    required String label,
    bool locked = false,
  }) {
    final color = done
        ? kGreen
        : locked
            ? context.border
            : kAmber;
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withAlpha(done ? 255 : 40),
            border: Border.all(color: color, width: 2),
          ),
          child: done
              ? const Icon(Icons.check, size: 14, color: kGreen)
              : locked
                  ? Icon(Icons.lock_outline, size: 12, color: context.txtFaint)
                  : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: locked ? context.txtFaint : context.txtMuted,
            fontWeight: done ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(BuildContext context, {required bool active}) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(1),
          color: active ? kGreen.withAlpha(120) : context.border,
        ),
      ),
    );
  }
}
