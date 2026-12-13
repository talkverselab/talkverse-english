import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_flavor.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import 'english_decor.dart';

/// 앱 가족 — 영어·토익·토익스피킹·OPIc 사이 이동(사용자 지시 2026-11-08 "앱 안에서 서로 오갈 수 있어야").
/// 깔려 있으면 그 앱을 열고(URL 스킴), 없으면 설치 안내(Zealot·스토어 주소).
class AppFamilyList extends StatelessWidget {
  const AppFamilyList({super.key});

  /// 설정의 「앱 가족」 칸을 보일지 — 나머지 앱이 스토어에 나올 때까지 숨긴다(없는 앱 광고·스토어 밖 설치 유도, 외부 리뷰 12-13).
  static const visible = false;

  static Future<void> open(BuildContext context, AppFlavor app) async {
    final uri = Uri.parse('${app.scheme}://open');
    var ok = false;
    try {
      ok = await canLaunchUrl(uri) && await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (ok || !context.mounted) return;
    // 스토어 밖 설치 주소로 보내지 않는다(외부 리뷰 12-13) — 스토어에 나오면 스토어 주소로 바꾼다
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(trf('{0} 앱이 이 기기에 없어요.', [app.nameKo]))));
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final app in AppFlavor.others)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line), boxShadow: kCardShadow),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => open(context, app),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    SealStamp(text: _seal(app), size: 40, color: _color(app)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(app.nameKo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                        const SizedBox(height: 2),
                        Text(tr(app.tagline), style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight)),
                      ]),
                    ),
                    const Icon(Icons.open_in_new, size: 18, color: AppColors.sumiLight),
                  ]),
                ),
              ),
            ),
          ),
        ),
    ]);
  }

  static String _seal(AppFlavor a) => switch (a) { AppFlavor.english => 'E', AppFlavor.toeic => 'T', AppFlavor.toeicSpeaking => 'TS', AppFlavor.opic => 'OP' };
  static Color? _color(AppFlavor a) => switch (a) { AppFlavor.english => null, AppFlavor.toeic => AppColors.matcha, AppFlavor.toeicSpeaking => AppColors.sakuraDeep, AppFlavor.opic => AppColors.kinBright };
}
