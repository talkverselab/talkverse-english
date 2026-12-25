import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/l10n.dart';
import '../core/theme.dart';

/// 이용약관·개인정보처리방침·환불 규정 주소 — 결제 화면·로그인·내 정보에서 같은 링크를 쓴다.
class Legal {
  Legal._();
  static const terms = 'https://talkverse.uk/terms/';
  static const privacy = 'https://talkverse.uk/talkverse/en/privacy/';
  static const refund = 'https://talkverse.uk/refund/';
  static Future<void> open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// 「이용약관 · 개인정보처리방침」 링크. [lead] = 앞에 붙는 안내(로그인 동의 문구).
class LegalLinks extends StatelessWidget {
  final String? lead;
  const LegalLinks({super.key, this.lead});

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        if (lead != null) Text(lead!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.45)),
        Wrap(alignment: WrapAlignment.center, children: [
          TextButton(onPressed: () => Legal.open(Legal.terms), child: Text(tr('이용약관'), style: const TextStyle(fontSize: 12, color: AppColors.ai))),
          TextButton(onPressed: () => Legal.open(Legal.privacy), child: Text(tr('개인정보처리방침'), style: const TextStyle(fontSize: 12, color: AppColors.ai))),
        ]),
      ]);
}
