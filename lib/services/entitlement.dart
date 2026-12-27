import 'package:flutter/foundation.dart' show Listenable;

import '../core/app_flavor.dart';
import '../core/review_build.dart';
import '../exam/exam_data.dart';
import 'account.dart';
import 'curriculum_plan.dart';
import 'dialogue_service.dart';
import 'purchase.dart';

/// 무료/유료 구분(PAYWALL_SPEC §2, 2026-11-23). 잠금 값은 서버 커리큘럼 JSON(단계 free·freeSenseLevels)이 정한다.
/// - 무료(2026-12-03 전 언어 공통): L0 자주 쓰는 문장 전부, 회화는 편 파일에 `free` 가 붙은 편(L1 절반 · L2~L4 다섯 편씩), 커리큘럼 1단계, 단어·발음 기본, 언어감각 S1~S5.
/// - 유료: 그 밖의 회화 편, 커리큘럼 2단계 이상, 언어감각 S6 이상.
/// - 토익·토익스피킹·OPIc 앱(2026-12-27, 「영어 올인원」): 단어·발음·뿌리 단어, 유형마다 `free` 세트(첫 세트), 회화 `free` 편은 무료, 나머지는 이용권.
class Entitlement {
  Entitlement._();

  /// 이용권이 있는가 — 이 기기의 스토어 구매 또는 로그인한 계정의 이용권(서버).
  static bool get owned => Purchase.active || Account.has(AppFlavor.current.authId);

  /// 잠금이 바뀔 수 있는 것들(구매·로그인) — 화면이 이걸 듣고 그 자리에서 열린다.
  static final Listenable changes = Listenable.merge([Purchase.owned, Account.entitlements]);

  static bool get premium => kReviewOpen || owned; // kReviewOpen = 리뷰 전용 빌드(기본 꺼짐)

  /// 커리큘럼 단계(1~5, 또는 서버 목록이 없을 때의 R 코드).
  static bool stageOpen(String n) {
    if (premium) return true;
    for (final s in CurriculumPlan.instance.stages) {
      if (s.n == n) return s.free;
    }
    return n == '1' || n == 'R0' || n == 'R1';
  }

  /// 회화 편 — 편 파일의 `free` 가 붙은 편만 이용권 없이 열린다(단계마다 무료 편이 있어 단계·주제 줄에는 자물쇠를 달지 않는다).
  static bool episodeOpen(Dialogue d) => premium || d.free || d.kind == 'custom'; // 내가 만든 회화는 잠그지 않는다

  /// 시험 연습 세트·이어 풀기 세트([ExamBook.isFree]).
  static bool examOpen(ExamBook b, Json s) => premium || b.isFree(s);

  /// 언어감각 급(0 부터 센 순서) — 앞 freeSenseLevels 급만 무료.
  static bool senseOpen(int levelIndex) => premium || levelIndex < CurriculumPlan.instance.freeSenseLevels;
}
