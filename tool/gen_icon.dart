// Génère assets/branding/icon.png (1024×1024) — pompe blanche sur dégradé
// bleu → cyan. Exécuter : `dart run tool/gen_icon.dart`.
//
// Régénérer seulement si le design change — le PNG est committé et consommé
// par `flutter_launcher_icons` (cf. pubspec.yaml).
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int _size = 1024;

// Palette — cohérente avec kBlue/kCyan du thème app.
const int _blueR = 0x3B, _blueG = 0x82, _blueB = 0xF6;
const int _cyanR = 0x06, _cyanG = 0xB6, _cyanB = 0xD4;

void main() {
  final canvas = img.Image(width: _size, height: _size);

  _fillGradient(canvas);
  _drawRoundedMask(canvas);
  _drawPump(canvas);

  final out = File('assets/branding/icon.png');
  out.parent.createSync(recursive: true);
  out.writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('✓ wrote ${out.path} ($_size×$_size)');
}

void _fillGradient(img.Image c) {
  // Diagonal gradient: top-left blue → bottom-right cyan.
  for (var y = 0; y < c.height; y++) {
    for (var x = 0; x < c.width; x++) {
      final t = (x + y) / (c.width + c.height);
      final r = _lerp(_blueR, _cyanR, t);
      final g = _lerp(_blueG, _cyanG, t);
      final b = _lerp(_blueB, _cyanB, t);
      c.setPixelRgb(x, y, r, g, b);
    }
  }
}

/// Clip to a rounded square by setting corners to transparent (alpha 0).
/// iOS masks the icon anyway; Android adaptive will use the foreground.
void _drawRoundedMask(img.Image c) {
  const radius = 192.0;
  final w = c.width, h = c.height;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final d = _distToRoundedRect(x + 0.5, y + 0.5, w, h, radius);
      if (d > 0) {
        c.setPixelRgba(x, y, 0, 0, 0, 0);
      }
    }
  }
}

double _distToRoundedRect(double x, double y, int w, int h, double r) {
  final dx = math.max(r - x, math.max(0, x - (w - r)));
  final dy = math.max(r - y, math.max(0, y - (h - r)));
  return math.sqrt(dx * dx + dy * dy) - r > 0
      ? math.sqrt(dx * dx + dy * dy) - r
      : -1;
}

/// Sobre, géométrique : corps de pompe + pistolet + tuyau.
void _drawPump(img.Image c) {
  final white = img.ColorRgba8(255, 255, 255, 255);

  // Corps (rectangle arrondi) — centré, ~50% de la taille.
  const cx = _size / 2;
  const bodyW = 360.0;
  const bodyH = 540.0;
  const bodyL = cx - bodyW / 2 - 30; // slight shift left to make room for hose
  const bodyT = (_size - bodyH) / 2 + 20;
  _fillRoundedRect(c, bodyL, bodyT, bodyW, bodyH, 40, white);

  // Écran (fenêtre assombrie) — soustrait au corps par un rectangle transparent.
  const scrW = 240.0;
  const scrH = 100.0;
  const scrL = bodyL + (bodyW - scrW) / 2;
  const scrT = bodyT + 60;
  _fillRoundedRect(
    c,
    scrL,
    scrT,
    scrW,
    scrH,
    16,
    img.ColorRgba8(255, 255, 255, 110),
  );

  // Pistolet (poignée latérale droite) — petit rectangle.
  const gripW = 60.0;
  const gripH = 140.0;
  const gripL = bodyL + bodyW - 10;
  const gripT = bodyT + 200;
  _fillRoundedRect(c, gripL, gripT, gripW, gripH, 14, white);

  // Tuyau — arc stylisé de la poignée au sommet du corps.
  const hoseStartX = gripL + gripW / 2;
  const hoseStartY = gripT;
  const hoseEndX = bodyL + bodyW - 40;
  const hoseEndY = bodyT - 20;
  _drawArc(c, hoseStartX, hoseStartY, hoseEndX, hoseEndY, 12, white);

  // Base (socle).
  const baseW = bodyW + 40;
  const baseH = 40.0;
  const baseL = bodyL - 20;
  const baseT = bodyT + bodyH;
  _fillRoundedRect(c, baseL, baseT, baseW, baseH, 16, white);
}

void _fillRoundedRect(
  img.Image c,
  double x,
  double y,
  double w,
  double h,
  double r,
  img.Color color,
) {
  final x0 = x.floor(), y0 = y.floor();
  final x1 = (x + w).ceil(), y1 = (y + h).ceil();
  for (var py = y0; py < y1; py++) {
    for (var px = x0; px < x1; px++) {
      if (px < 0 || py < 0 || px >= c.width || py >= c.height) continue;
      if (_insideRoundedRect(px + 0.5, py + 0.5, x, y, w, h, r)) {
        _blendPixel(c, px, py, color);
      }
    }
  }
}

bool _insideRoundedRect(
  double px,
  double py,
  double x,
  double y,
  double w,
  double h,
  double r,
) {
  if (px < x || py < y || px > x + w || py > y + h) return false;
  final cx = math.max(x + r, math.min(px, x + w - r));
  final cy = math.max(y + r, math.min(py, y + h - r));
  final dx = px - cx, dy = py - cy;
  return dx * dx + dy * dy <= r * r;
}

/// Arc de cercle simple approximé par segments de ligne épais.
void _drawArc(
  img.Image c,
  double x0,
  double y0,
  double x1,
  double y1,
  double thickness,
  img.Color color,
) {
  // Paramétrisation : courbe quadratique, contrôle à mi-chemin surélevé.
  final cx = (x0 + x1) / 2 + 60;
  final cy = math.min(y0, y1) - 60;
  const steps = 80;
  for (var i = 0; i < steps; i++) {
    final t1 = i / steps;
    final t2 = (i + 1) / steps;
    final a = _quadratic(x0, y0, cx, cy, x1, y1, t1);
    final b = _quadratic(x0, y0, cx, cy, x1, y1, t2);
    _drawThickLine(c, a.dx, a.dy, b.dx, b.dy, thickness, color);
  }
}

({double dx, double dy}) _quadratic(
  double x0,
  double y0,
  double cx,
  double cy,
  double x1,
  double y1,
  double t,
) {
  final u = 1 - t;
  return (
    dx: u * u * x0 + 2 * u * t * cx + t * t * x1,
    dy: u * u * y0 + 2 * u * t * cy + t * t * y1,
  );
}

void _drawThickLine(
  img.Image c,
  double x0,
  double y0,
  double x1,
  double y1,
  double thickness,
  img.Color color,
) {
  final r = thickness / 2;
  final minX = math.min(x0, x1) - r, maxX = math.max(x0, x1) + r;
  final minY = math.min(y0, y1) - r, maxY = math.max(y0, y1) + r;
  for (var py = minY.floor(); py <= maxY.ceil(); py++) {
    for (var px = minX.floor(); px <= maxX.ceil(); px++) {
      if (px < 0 || py < 0 || px >= c.width || py >= c.height) continue;
      if (_distToSegment(px + 0.5, py + 0.5, x0, y0, x1, y1) <= r) {
        _blendPixel(c, px, py, color);
      }
    }
  }
}

double _distToSegment(
  double px,
  double py,
  double x0,
  double y0,
  double x1,
  double y1,
) {
  final dx = x1 - x0, dy = y1 - y0;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) {
    return math.sqrt((px - x0) * (px - x0) + (py - y0) * (py - y0));
  }
  final t = (((px - x0) * dx + (py - y0) * dy) / len2).clamp(0.0, 1.0);
  final cx = x0 + t * dx, cy = y0 + t * dy;
  return math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy));
}

void _blendPixel(img.Image c, int x, int y, img.Color color) {
  final alpha = color.a / 255;
  final existing = c.getPixel(x, y);
  final r = (color.r * alpha + existing.r * (1 - alpha)).round();
  final g = (color.g * alpha + existing.g * (1 - alpha)).round();
  final b = (color.b * alpha + existing.b * (1 - alpha)).round();
  c.setPixelRgba(x, y, r, g, b, 255);
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();
