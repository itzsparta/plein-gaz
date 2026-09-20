// lib/widgets/address_search_bar.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';

class AddressSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? searchLabel;
  final bool geolocating;
  final bool searching;
  final String? searchError;
  final ValueChanged<String> onSubmit;
  final VoidCallback onClear;
  final VoidCallback onGeolocate;
  final double fieldRightInset;

  const AddressSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.searchLabel,
    required this.onSubmit,
    required this.onClear,
    required this.onGeolocate,
    this.geolocating = false,
    this.searching = false,
    this.searchError,
    this.fieldRightInset = 0,
  });

  @override
  State<AddressSearchBar> createState() => _AddressSearchBarState();
}

class _AddressSearchBarState extends State<AddressSearchBar> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChanged);
    widget.focusNode.onKeyEvent = _handleKeyEvent;
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChanged);
    widget.focusNode.onKeyEvent = null;
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _onFocusChanged() {
    if (mounted) setState(() => _focused = widget.focusNode.hasFocus);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      widget.focusNode.unfocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _submit() {
    final query = widget.controller.text.trim();
    if (query.length < 3) return;
    widget.focusNode.unfocus();
    widget.onSubmit(query);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(right: widget.fieldRightInset),
          child: _buildTextField(context),
        ),
        if (widget.searchError != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              widget.searchError!,
              style: const TextStyle(color: Colors.red, fontSize: 11),
            ),
          ),
        ] else if (widget.searchLabel != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.place, size: 12, color: kBlue),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  widget.searchLabel!,
                  style: TextStyle(color: context.txtDim, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildTextField(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: kBlue.withValues(alpha: 0.18),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        style: TextStyle(color: context.txt, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Ville ou adresse…',
          hintStyle: TextStyle(color: context.txtFaint, fontSize: 14),
          prefixIcon: _buildPrefixIcon(context),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          suffixIcon: _buildSuffixIcon(context),
          suffixIconConstraints: const BoxConstraints(minWidth: 44),
          isDense: true,
          filled: true,
          fillColor: context.field.withValues(alpha: 0.92),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: context.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: context.border.withValues(alpha: 0.6),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kBlue, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildPrefixIcon(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: widget.searching
          ? const Padding(
              key: ValueKey('loading'),
              padding: EdgeInsets.only(left: 14, right: 8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: kBlue),
              ),
            )
          : Padding(
              key: const ValueKey('search'),
              padding: const EdgeInsets.only(left: 14, right: 8),
              child: Icon(
                Icons.search_rounded,
                color: _focused ? kBlue : context.txtDim,
                size: 20,
              ),
            ),
    );
  }

  Widget? _buildSuffixIcon(BuildContext context) {
    final hasContent =
        widget.searchLabel != null || widget.controller.text.isNotEmpty;
    if (hasContent) {
      return _SuffixIconBtn(
        key: const ValueKey('clear'),
        icon: Icons.close_rounded,
        tooltip: 'Effacer',
        onTap: () {
          widget.controller.clear();
          widget.onClear();
        },
      );
    }
    if (widget.geolocating) {
      return const Padding(
        padding: EdgeInsets.only(right: 10),
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2, color: kBlue),
        ),
      );
    }
    return _SuffixIconBtn(
      key: const ValueKey('gps'),
      icon: Icons.my_location_rounded,
      tooltip: 'Ma position GPS',
      accent: true,
      onTap: widget.onGeolocate,
    );
  }
}

class _SuffixIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool accent;

  const _SuffixIconBtn({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = accent ? kBlue : context.txtDim;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Tooltip(
            message: tooltip,
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}
