import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import 'tts_service.dart';

/// L0 문장 듣기 — 서버 음성 목록에 그 문장의 녹음이 있으면 녹음, 없으면 기기 TTS(베트남어앱 speakPhrase 와 같은 순서, 2026-12-02).
/// 목록 `GET https://auth.talkverse.uk/art/en/audio/manifest` 에서 episode 가 `l0_` 로 시작하는 줄을 문장 글자(text)로 찾는다.
/// 녹음은 mp4(소리만)라 이미 쓰는 video_player 로 튼다 — 새 패키지를 더하지 않는다.
class L0Audio {
  L0Audio._();
  static const manifestUrl = 'https://auth.talkverse.uk/art/en/audio/manifest';
  static Future<Map<String, String>>? _map;
  static VideoPlayerController? _player;
  static int _seq = 0;

  static String norm(String s) => s.replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

  /// 음성 목록(JSON) → 문장 글자 → 주소. 같은 문장이 여러 목소리면 처음 것.
  @visibleForTesting
  static Map<String, String> parse(String body) {
    final j = jsonDecode(body) as Map<String, dynamic>;
    final base = '${j['base'] ?? 'https://auth.talkverse.uk/art/'}';
    final out = <String, String>{};
    for (final x in (j['items'] as List? ?? const []).whereType<Map>()) {
      if (!'${x['episode']}'.startsWith('l0_') || x['key'] == null) continue;
      out.putIfAbsent(norm('${x['text'] ?? ''}'), () => '$base${x['key']}');
    }
    return out;
  }

  static Future<Map<String, String>> _load() async {
    if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) return const {};
    try {
      final r = await http.get(Uri.parse(manifestUrl)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) return parse(utf8.decode(r.bodyBytes));
    } catch (_) {}
    _map = null; // 못 받았으면 다음에 다시 본다
    return const {};
  }

  static Future<void> speak(String en) async {
    final my = ++_seq;
    await stop(keepSeq: true);
    final url = (await (_map ??= _load()))[norm(en)];
    if (my != _seq) return;
    if (url != null) {
      try {
        final c = VideoPlayerController.networkUrl(Uri.parse(url));
        _player = c;
        await c.initialize().timeout(const Duration(seconds: 8));
        if (my != _seq) return;
        await c.play();
        return;
      } catch (_) {
        await _dispose();
      }
    }
    if (my == _seq) await TtsService.instance.speak(en);
  }

  static Future<void> _dispose() async {
    final c = _player;
    _player = null;
    try {
      await c?.dispose();
    } catch (_) {}
  }

  static Future<void> stop({bool keepSeq = false}) async {
    if (!keepSeq) _seq++;
    await _dispose();
    try {
      await TtsService.instance.stop();
    } catch (_) {}
  }
}
