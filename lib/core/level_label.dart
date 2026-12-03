// 화면에 보이는 단계 이름(사용자 2026-12-01, VI_STANDARD §1). 내부 키(R0~R4)·파일 경로·편 id 는 그대로 둔다.

/// 절벽 구간 R1·R3~R6 → L0·L1·L2·L3·L4(끝 순위 64·435·1,136·1,353·1,626). 2026-12-03 L0A·L0B 를 L0 하나로 합침 — 옛 키 R2 도 L0 로 읽는다. N = 수 낱말. 그 밖(C·X·BIZ 등)은 그대로.
const kCliffNames = {'R1': 'L0', 'R2': 'L0', 'R3': 'L1', 'R4': 'L2', 'R5': 'L3', 'R6': 'L4', 'N': '수'};
String cliffLabel(String region) => kCliffNames[region] ?? region;

/// 회화 단계 R1~R4 → L1~L4. R0(왕초보)은 번호 없이 이름으로(회화 단계는 L1~L4 네 단계뿐). 그 밖(T1·B1)은 그대로.
String convLabel(String region) => region == 'R0' ? '왕초보' : region.replaceFirst(RegExp(r'^R(?=[1-4]$)'), 'L');
