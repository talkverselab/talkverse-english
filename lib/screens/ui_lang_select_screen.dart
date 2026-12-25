import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/ui_lang.dart';

/// 화면 언어 고르기 — 앱을 처음 열 때 한 번, 그 뒤에는 「나 → 화면 언어」에서(2026-12-03).
/// [onDone] 이 있으면 고른 뒤 그것을 부르고(첫 실행), 없으면 고르는 즉시 앱 전체가 새 언어로 다시 뜬다.
class UiLangSelectScreen extends StatefulWidget {
  final VoidCallback? onDone;
  const UiLangSelectScreen({super.key, this.onDone});

  @override
  State<UiLangSelectScreen> createState() => _UiLangSelectScreenState();
}

class _UiLangSelectScreenState extends State<UiLangSelectScreen> {
  late String _pick = UiLang.chosen ? UiLang.code : UiLang.guess();
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    if (widget.onDone != null) {
      await UiLang.set(_pick); // 앱이 다시 그려지며 다음 화면으로 간다
      if (mounted) widget.onDone!();
    } else {
      Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
      await UiLang.set(_pick);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: widget.onDone == null ? AppBar(title: Text(tr('화면 언어'))) : null,
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 20),
          // 첫 줄은 기기 언어로 짐작한 말, 둘째 줄은 영어(짐작이 틀렸을 때를 위해)
          Text(tr('언어를 골라 주세요'), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumi, fontSize: 22, fontWeight: FontWeight.w900)),
          if (UiLang.code != 'en') ...[
            const SizedBox(height: 4),
            const Text('Choose your language', style: TextStyle(color: AppColors.muted, fontSize: 15)),
          ],
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              children: [
                for (final (code, name, _) in UiLang.langs)
                  Card(
                    elevation: 0,
                    color: code == _pick ? AppColors.sumi.withValues(alpha: 0.08) : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: code == _pick ? AppColors.sumi : Colors.black12, width: code == _pick ? 2 : 1),
                    ),
                    child: ListTile(
                      key: ValueKey('ui-lang-$code'),
                      title: Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                      trailing: code == _pick ? const Icon(Icons.check_circle_rounded, color: AppColors.sumi) : null,
                      onTap: () => setState(() => _pick = code),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('ui-lang-ok'),
                onPressed: _busy ? null : _confirm,
                child: Text(_busy ? '…' : 'OK · ${UiLang.nameOf(_pick)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
