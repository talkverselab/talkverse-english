import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/script_sync.dart';

/// L0 상황 지도(12-13, 본보기 = 한국어앱 lib/features/l0/l0_map.dart). 장소 = `assets/data/map_places.json`(모든 나라 지도가 같은 배치,
/// 이름만 화면 언어로), 그림 = `assets/images/map/l0_town.jpg`(서버 auth.talkverse.uk/art/map/en/l0_town.jpg 와 같은 것, 12-13 내려받음 — 영어권 동네).
/// 그림을 못 읽으면 코드로 그린 동네(_TownPainter).
class L0Place {
  final String id, name, emoji;
  final double x, y;
  const L0Place(this.id, this.name, this.emoji, this.x, this.y);

  static List<L0Place> parse(String raw) => [
        for (final p in ((jsonDecode(raw) as Map<String, dynamic>)['places'] as List).cast<Map<String, dynamic>>())
          L0Place(p['id'] as String, p['name'] as String, p['emoji'] as String? ?? '📍', ((p['ix'] ?? p['x']) as num).toDouble(), ((p['iy'] ?? p['y']) as num).toDouble()),
      ];

  static Future<List<L0Place>>? _f;
  static int _rev = 0;
  static Future<List<L0Place>> load() {
    if (_rev != ScriptSync.instance.rev) _f = null; // 읽은 뒤에 서버 원고가 새로 왔다
    _rev = ScriptSync.instance.rev;
    return _f ??= ScriptSync.instance.load('map_places.json').then(parse).catchError((Object _) => const <L0Place>[]);
  }
}

/// 상황 묶음 — `assets/data/sentences/en_l0_bundles.json`.
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
  static Future<List<L0Bundle>>? _f;
  static int _rev = 0;
  static Future<List<L0Bundle>> load() {
    if (_rev != ScriptSync.instance.rev) _f = null; // 읽은 뒤에 서버 원고가 새로 왔다
    _rev = ScriptSync.instance.rev;
    return _f ??= ScriptSync.instance.load('sentences/en_l0_bundles.json').then((raw) => [
          for (final b in ((jsonDecode(raw) as Map<String, dynamic>)['sets'] as List).cast<Map<String, dynamic>>())
            L0Bundle(b['id'] as String, b['title'] as String, b['place'] as String, (b['ids'] as List).cast<String>()),
        ]).catchError((Object _) => const <L0Bundle>[]);
  }
}

const double _aspect = 3 / 2;

class L0PlaceMap extends StatelessWidget {
  final List<L0Place> places;
  final Map<String, int> done; // 장소별 끝낸 묶음 수
  final Map<String, int> total; // 장소별 묶음 수
  final void Function(L0Place) onTap;
  const L0PlaceMap({super.key, required this.places, required this.done, required this.total, required this.onTap});

  /// 좁은 화면에서는 지도를 이 너비로 그리고 옆으로 밀어 본다(핀 44pt·이름표가 겹치지 않게).
  static const minWidth = 520.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, outer) {
        if (outer.maxWidth >= minWidth) return _map();
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: minWidth, child: _map()));
      });

  Widget _map() => AspectRatio(
        aspectRatio: _aspect,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
          child: LayoutBuilder(builder: (context, c) {
            // 핀은 44pt 이상(외부 리뷰 12-13 — ko 의 작은 핀·가려진 이름표)
            final pin = (c.maxWidth / 9).clamp(44.0, 60.0);
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Image.asset(assetPath('assets/images/map/l0_town.jpg'), fit: BoxFit.cover, errorBuilder: (_, _, _) => const CustomPaint(painter: _TownPainter())),
              ),
              for (final p in places)
                Positioned(
                  left: (p.x * c.maxWidth - pin * 1.1).clamp(0.0, c.maxWidth - pin * 2.2),
                  top: (p.y * c.maxHeight - pin * 0.9).clamp(0.0, c.maxHeight - pin * 1.5),
                  width: pin * 2.2,
                  child: Center(child: _Pin(place: p, size: pin, done: done[p.id] ?? 0, total: total[p.id] ?? 0, onTap: () => onTap(p))),
                ),
            ]);
          }),
        ),
      );
}

/// 동네 바탕 — 잔디, 큰길 두 줄·골목, 아래쪽 강, 건물 블록, 나무.
class _TownPainter extends CustomPainter {
  const _TownPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEAF4E4));
    // 건물 블록(옅은 색 사각형)
    final blocks = <(double, double, double, double, int)>[
      (0.04, 0.08, 0.26, 0.30, 0xFFFFF1DC),
      (0.32, 0.06, 0.20, 0.26, 0xFFE3EEFF),
      (0.58, 0.08, 0.20, 0.26, 0xFFFBE4E8),
      (0.80, 0.06, 0.17, 0.28, 0xFFEDE7FB),
      (0.04, 0.50, 0.30, 0.22, 0xFFE6F3F0),
      (0.58, 0.48, 0.22, 0.22, 0xFFFFF1DC),
      (0.82, 0.48, 0.16, 0.24, 0xFFE3EEFF),
    ];
    for (final (x, y, bw, bh, col) in blocks) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * w, y * h, bw * w, bh * h), Radius.circular(w * 0.015)), Paint()..color = Color(col));
    }
    // 한강(아래)
    final river = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(w * 0.3, h * 0.88, w * 0.6, h * 1.0, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFFBFE0F2));
    // 길
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = h * 0.07
      ..strokeCap = StrokeCap.round;
    final edge = Paint()
      ..color = const Color(0xFFD8DEE6)
      ..strokeWidth = h * 0.07 + 2
      ..strokeCap = StrokeCap.round;
    final lines = <(Offset, Offset)>[
      (Offset(0, h * 0.42), Offset(w, h * 0.42)),
      (Offset(0, h * 0.78), Offset(w, h * 0.78)),
      (Offset(w * 0.30, 0), Offset(w * 0.30, h * 0.9)),
      (Offset(w * 0.56, 0), Offset(w * 0.56, h * 0.9)),
      (Offset(w * 0.79, h * 0.42), Offset(w * 0.79, h * 0.78)),
    ];
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, edge);
    }
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, road);
    }
    // 가운데 점선(큰길)
    final dash = Paint()
      ..color = const Color(0xFFF2C14E)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < w; x += 14) {
      canvas.drawLine(Offset(x, h * 0.42), Offset(math.min(x + 7, w), h * 0.42), dash);
    }
    // 나무
    final tree = Paint()..color = const Color(0xFF9FD3A1);
    final r = w * 0.018;
    for (final (x, y) in const [(0.08, 0.86), (0.14, 0.84), (0.22, 0.87), (0.44, 0.86), (0.50, 0.84), (0.88, 0.84), (0.95, 0.86), (0.40, 0.66), (0.46, 0.70), (0.26, 0.20), (0.53, 0.30)]) {
      canvas.drawCircle(Offset(x * w, y * h), r, tree);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Pin extends StatelessWidget {
  final L0Place place;
  final double size;
  final int done, total;
  final VoidCallback onTap;
  const _Pin({required this.place, required this.size, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final all = total > 0 && done >= total;
    return Semantics(
      button: true,
      label: tr(place.name),
      child: GestureDetector(
        key: ValueKey('l0-pin-${place.id}'),
        onTap: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: all ? AppColors.matcha : AppColors.sumi, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Text(place.emoji, style: TextStyle(fontSize: size * 0.46)),
            ),
            if (total > 0)
              Positioned(
                right: -6,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: done > 0 ? AppColors.matcha : AppColors.muted, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
                  child: Text('$done/$total', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
          ]),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(8)),
            constraints: BoxConstraints(maxWidth: size * 2.1),
            child: Text(tr(place.name), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: (size * 0.24).clamp(10.5, 12.5), fontWeight: FontWeight.w800, color: AppColors.sumi)),
          ),
        ]),
      ),
    );
  }
}
