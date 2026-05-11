import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pleingaz/services/charging_service.dart';

void main() {
  group('cellKey', () {
    test('same cell for nearby coords', () {
      final k1 = cellKeyForTest(48.8566, 2.3522);
      final k2 = cellKeyForTest(48.8570, 2.3530); // ~50m écart
      expect(k1, equals(k2));
    });

    test('different cell for distant coords', () {
      final k1 = cellKeyForTest(48.8566, 2.3522);
      final k2 = cellKeyForTest(48.9000, 2.4000); // ~5km écart
      expect(k1, isNot(equals(k2)));
    });
  });

  group('bboxCells', () {
    test('returns multiple cells for large bbox', () {
      final bbox = LatLngBounds(
        const LatLng(48.84, 2.32),
        const LatLng(48.88, 2.39),
      );
      final cells = bboxCellsForTest(bbox);
      expect(cells.length, greaterThan(1));
    });

    test('returns at least one cell', () {
      final bbox = LatLngBounds(
        const LatLng(48.856, 2.352),
        const LatLng(48.857, 2.353),
      );
      final cells = bboxCellsForTest(bbox);
      expect(cells.length, greaterThanOrEqualTo(1));
    });
  });
}
