import 'package:flutter/material.dart';

import '../core/theme.dart';

/// 오늘의 학습 카드 — 현재 진행 중인 에피소드 (후지산 일러스트 + progress).
class TodayMissionCard extends StatelessWidget {
  final String level;
  final String lessonTitle;
  final String lessonSubtitle;
  final int progress;
  final int total;
  final VoidCallback? onTap;

  const TodayMissionCard({
    super.key,
    required this.level,
    required this.lessonTitle,
    required this.lessonSubtitle,
    required this.progress,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.beniDeep, AppColors.beni],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.kin, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.beni.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: CustomPaint(
                size: const Size(170, 100),
                painter: _DecorPainter(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.kinBright,
                          border: Border.all(color: AppColors.kinDeep, width: 0.6),
                        ),
                        child: Text(
                          level,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.sumi,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    lessonTitle,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: AppColors.washi,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    lessonSubtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.washi.withValues(alpha: 0.85),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '$progress / $total',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.kinBright,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.washi.withValues(alpha: 0.25),
                          border: Border.all(color: AppColors.kin, width: 0.6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: total > 0 ? (progress / total).clamp(0.0, 1.0) : 0,
                        child: Container(height: 8, color: AppColors.kinBright),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 카드 오른쪽 아래 꾸밈 — 겹친 동그라미 둘(뜻 없는 무늬)
class _DecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawCircle(Offset(w * 0.78, h * 0.9), h * 0.62, Paint()..color = AppColors.washi.withValues(alpha: 0.07));
    canvas.drawCircle(Offset(w * 0.42, h * 1.05), h * 0.42, Paint()..color = AppColors.kinBright.withValues(alpha: 0.16));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
