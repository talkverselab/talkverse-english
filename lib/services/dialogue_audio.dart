import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import 'learner_prefs.dart';
import 'tts_service.dart';

/// 회화 대사의 녹음(서버 음성 목록) — 있으면 녹음, 없으면 기기 음성(2026-12-03, 베트남어앱 체크리스트 1-7).
/// 목록 `GET https://auth.talkverse.uk/art/en/audio/manifest` 의 줄을 **대사 글자**로 찾는다(편 id `l0_` 는 자주 쓰는 문장이라 뺀다).
/// 글자가 같아야 틀므로 대사를 고치면 그 줄은 녹음을 다시 올릴 때까지 기기 음성으로 읽힌다. 녹음을 올리면 새 빌드 없이 앱이 따라온다.
/// 학습자(A) 줄은 학습자 성별 판(m·f), 이름을 바꿔 녹음과 글자가 달라지면 기기 음성.
class DialogueAudio {
  DialogueAudio._();
  static const manifestUrl = 'https://auth.talkverse.uk/art/en/audio/manifest';
  static Future<Map<String, Map<String, String>>>? _map;
  static VideoPlayerController? _player;
  static Completer<void>? _wait;
  static int _seq = 0;

  static String norm(String s) => s.toLowerCase().replaceAll('’', "'").replaceAll(RegExp(r"[^a-z0-9']+"), ' ').trim();

  /// 음성 목록(JSON) → 대사 글자 → {m: 주소, f: 주소}. 같은 글자가 여러 편에 있으면 처음 것.
  @visibleForTesting
  static Map<String, Map<String, String>> parse(String body) {
    final j = jsonDecode(body) as Map<String, dynamic>;
    final base = '${j['base'] ?? 'https://auth.talkverse.uk/art/'}';
    final out = <String, Map<String, String>>{};
    for (final x in (j['items'] as List? ?? const []).whereType<Map>()) {
      if ('${x['episode']}'.startsWith('l0_') || x['key'] == null) continue;
      final k = norm('${x['text'] ?? ''}');
      if (k.isEmpty) continue;
      out.putIfAbsent(k, () => {}).putIfAbsent('${x['voice'] ?? 'm'}', () => '$base${x['key']}');
    }
    return out;
  }

  static Future<Map<String, Map<String, String>>> _load() async {
    if (kIsWeb || Platform.environment.containsKey('FLUTTER_TEST')) return const {};
    try {
      final r = await http.get(Uri.parse(manifestUrl)).timeout(const Duration(seconds: 8));
      if (r.statusCode == 200) return parse(utf8.decode(r.bodyBytes));
    } catch (_) {}
    _map = null; // 못 받았으면 다음에 다시 본다
    return const {};
  }

  /// 앱을 열 때 목록을 미리 받아 둔다(첫 줄이 늦지 않게).
  static void warm() => _map ??= _load();

  /// 대사 한 줄 — 녹음이 있으면 끝까지 틀고 돌아온다(재생 패널이 차례로 읽게), 없으면 기기 음성. [rate] 는 기기 음성 속도(0.45 = 보통).
  static Future<void> speak(String text, {required String gender, double? rate}) async {
    final my = ++_seq;
    await _dispose();
    final v = (await (_map ??= _load()))[norm(text)];
    if (my != _seq) return;
    final url = v == null ? null : (v[LearnerPrefs.isFemale ? 'f' : 'm'] ?? v['m'] ?? v['f']);
    if (url != null) {
      try {
        await TtsService.instance.stopTtsOnly();
        final c = VideoPlayerController.networkUrl(Uri.parse(url));
        _player = c;
        await c.initialize().timeout(const Duration(seconds: 8));
        if (my != _seq) return;
        if (rate != null) await c.setPlaybackSpeed((rate / 0.45).clamp(0.5, 1.5));
        final done = _wait = Completer<void>();
        void tick() {
          final p = c.value;
          if (!done.isCompleted && (p.hasError || (p.duration > Duration.zero && p.position >= p.duration - const Duration(milliseconds: 60)))) done.complete();
        }

        c.addListener(tick);
        await c.play();
        await done.future.timeout(c.value.duration + const Duration(seconds: 4), onTimeout: () {});
        c.removeListener(tick);
        return;
      } catch (_) {
        await _dispose();
        if (my != _seq) return;
      }
    }
    await TtsService.instance.speakAs(text, gender: gender, rate: rate);
  }

  static Future<void> _dispose() async {
    final c = _player, w = _wait;
    _player = null;
    _wait = null;
    if (w != null && !w.isCompleted) w.complete();
    try {
      await c?.dispose();
    } catch (_) {}
  }

  /// 녹음만 멈춘다(기기 음성은 TtsService.stop 이 이 함수를 함께 부른다).
  static Future<void> stop() async {
    _seq++;
    await _dispose();
  }
}
