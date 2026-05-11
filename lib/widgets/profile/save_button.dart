import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// Bouton de sauvegarde animé : idle → chargement → succès.
class ProfileSaveButton extends StatelessWidget {
  const ProfileSaveButton({
    super.key,
    required this.saving,
    required this.saved,
    required this.onPressed,
  });

  final bool saving;
  final bool saved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (saving) {
      child = const SizedBox(
        key: ValueKey('loading'),
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          color: Colors.white,
        ),
      );
    } else if (saved) {
      child = const Row(
        key: ValueKey('saved'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_outline, size: 20),
          SizedBox(width: 8),
          Text('Enregistré !', style: TextStyle(fontSize: 16)),
        ],
      );
    } else {
      child = const Row(
        key: ValueKey('idle'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.save_outlined, size: 20),
          SizedBox(width: 8),
          Text('Enregistrer mes préférences', style: TextStyle(fontSize: 16)),
        ],
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: saving ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: saved ? kGreen : kBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: child,
        ),
      ),
    );
  }
}
