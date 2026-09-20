import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/providers/app_bootstrap_provider.dart';

void main() {
  testWidgets('la premiere frame ne depend pas du bootstrap', (tester) async {
    final completer = Completer<void>();
    var built = false;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appBootstrapProvider.overrideWith((ref) => completer.future),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            ref.watch(appBootstrapProvider);
            built = true;
            return const SizedBox();
          },
        ),
      ),
    );

    // Le bootstrap n'est toujours pas terminé, l'arbre est pourtant construit.
    expect(built, isTrue);
    expect(completer.isCompleted, isFalse);
    completer.complete();
    await tester.pumpAndSettle();
  });
}
