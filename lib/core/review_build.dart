/// 리뷰 전용 빌드 — 이용권 없이 모든 편·단계를 연다(사용자 리뷰용, 2026-12-08).
/// `--dart-define=REVIEW_OPEN=true` 로 빌드할 때만 켜진다(`.github/workflows/review.yml` 하나만 넘긴다). 기본값은 꺼짐.
/// 제출 빌드(release.yml · tools/ios_release.sh · tools/apk_build.sh)에는 이 값을 넘기지 않는다 — release.yml 이 빌드 전에 검사한다.
/// 켜진 빌드는 화면 오른쪽 위에 「리뷰용」 띠가 보이고 앱 ID 도 다르다(`.review`).
const bool kReviewOpen = bool.fromEnvironment('REVIEW_OPEN');
