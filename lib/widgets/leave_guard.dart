import 'package:flutter/material.dart';

import '../core/l10n.dart';

/// 푸는 중인 시험·퀴즈에서 뒤로 가기(제스처·단추)를 누르면 한 번 묻는다(외부 리뷰 12-13 — 실수로 나가면 푼 것이 사라지던 것).
/// [busy] 가 false 면 그냥 나간다.
class LeaveGuard extends StatelessWidget {
  final bool busy;
  final Widget child;
  const LeaveGuard({super.key, required this.busy, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !busy,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final nav = Navigator.of(context);
          final leave = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              content: Text(tr('그만할까요? 지금 푸는 문제는 저장되지 않아요.')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('계속하기'))),
                TextButton(key: const Key('leave-yes'), onPressed: () => Navigator.pop(c, true), child: Text(tr('그만하기'))),
              ],
            ),
          );
          if (leave == true && nav.mounted) nav.pop();
        },
        child: child,
      );
}
