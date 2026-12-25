import 'package:flutter/material.dart';

import '../core/ui_lang.dart';
import '../core/l10n.dart';
import '../services/usage.dart';
import '../core/level_label.dart';
import '../services/entitlement.dart';
import 'paywall_screen.dart';
import '../core/platform.dart';
import '../core/pane.dart';
import '../core/theme.dart';
import '../widgets/lemma_text.dart';
import '../widgets/stress_toggle.dart';
import '../services/dialogue_service.dart';
import '../services/learner_prefs.dart';
import '../services/tts_service.dart';
import '../services/dialogue_audio.dart';
import '../widgets/episode_play_pane.dart';
import '../widgets/english_decor.dart';
import 'dialogue_card_screen.dart';
import '../widgets/gram_note.dart';

/// 회화(R0~R4) 주제 목록 → 편 목록 → 편 화면 — Grok UXUI 시안 02 「만화책 읽기형」(사용자 확정 2026-11-02).
/// 아이패드: 홈 맨 위 「오늘의 컷」, 편 화면 = 왼쪽 대화 스크립트 + 오른쪽 큰 장면 컷(말풍선) + 하단 재생 컨트롤.
/// 폰: 각 단계가 push, 재생은 전체 화면(컷 위·스크립트 아래).
class DialogueHomeScreen extends StatefulWidget {
  const DialogueHomeScreen({super.key});
  @override
  State<DialogueHomeScreen> createState() => _DialogueHomeScreenState();
}

class _DialogueHomeScreenState extends State<DialogueHomeScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    DialogueService.instance.ensureLoaded().then((_) {
      if (mounted) setState(() => _loading = false);
    });
    DialogueService.instance.revision.addListener(_onRevision); // 서버 원고를 받아 다시 읽으면 목록을 다시 그린다
  }

  void _onRevision() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    DialogueService.instance.revision.removeListener(_onRevision);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final svc = DialogueService.instance;
    final level = svc.level; // R0 왕초보 / R1 초보
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text(
          tr('회화'),
          style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.beni))
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
              children: [
                _TodayCut(level: level),
                if (svc.all.isEmpty) _empty(),
                const SizedBox(height: 10),
                // 「토크버스 필수 회화」 — 서버 원고의 `series` 가 있는 편만, 회화 목록 맨 위 줄(12-14 사용자 지시)
                if (svc.essentials().isNotEmpty) _EssentialRow(count: svc.essentials().length, onTap: () => openPane(context, (_) => const EssentialListScreen())),
                // 왕초보/초보 전환은 R0 구조가 생긴 뒤에(공통 프롬프터 §5) — 지금은 레벨별로 모두 보인다.
                for (final lv in DialogueService.levels)
                  if (svc.count(lv) > 0) ...[
                    _LevelHeader(lv: lv, count: svc.count(lv)),
                    // 주제 줄에서는 필수 편을 뺀다(맨 위 줄에 있으므로)
                    for (final isl in svc.islandsOf(lv))
                      if (svc.list(region: lv, island: isl).any((d) => !d.essential))
                        _IslandRow(
                          lv: lv,
                          island: isl,
                          count: svc.list(region: lv, island: isl).where((d) => !d.essential).length,
                          onTap: () => openPane(context, (_) => DialogueListScreen(region: lv, island: isl)),
                        ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
    );
  }

  Widget _empty() => Container(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
    decoration: BoxDecoration(
      color: AppColors.washiDeep,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        const Icon(Icons.auto_stories_outlined, color: AppColors.beni, size: 30),
        const SizedBox(height: 8),
        Text(
          tr('회화가 곧 들어옵니다'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi),
        ),
        const SizedBox(height: 4),
        Text(
          tr('들어오면 레벨(L1~L4) · 주제별로 여기에 보이고, 맨 위에 「오늘의 컷」이 열려요.'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.sumiLight, height: 1.4),
        ),
      ],
    ),
  );
}

/// 「오늘의 컷」 — 마지막으로 열었던 편(없으면 현재 레벨 첫 편)의 장면 컷 + 읽기 시작(시안 02 홈).
class _TodayCut extends StatelessWidget {
  final String level;
  const _TodayCut({required this.level});

  @override
  Widget build(BuildContext context) {
    final svc = DialogueService.instance;
    final last = svc.lastOpenedId != null ? svc.byId(svc.lastOpenedId!) : null;
    final d = last ?? (svc.list(region: level).isNotEmpty ? svc.list(region: level).first : null);
    if (d == null) return const SizedBox.shrink();
    final wide = isWide(context);
    final t = d.turns.first;
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tr(last == null ? '오늘의 컷' : '이어서 읽기'),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.beni, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          '${d.emoji} ${d.title}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.sumi),
        ),
        const SizedBox(height: 2),
        Text(
          '${tr(DialogueService.levelKo[d.region] ?? convLabel(d.region))} · ${tr(DialogueService.islandKo[d.island] ?? d.island)} · ${trf('{0}턴', [d.turns.length])}',
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 6),
        Text(
          d.sceneShown,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.sumiLight, height: 1.4),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () => openPane(context, (_) => DialogueScreen(dialogue: d)),
          style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, shape: const StadiumBorder(), visualDensity: VisualDensity.compact),
          icon: const Icon(Icons.menu_book_rounded, size: 18),
          label: Text(tr('읽기 시작'), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
    final cut = SizedBox(
      height: wide ? 230 : 196,
      child: SceneCut(dialogue: d, turn: t, bubble: true),
    ); // 그림 + 아래 대사 띠(그림을 덮지 않음)
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.washi,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
        boxShadow: kCardShadow,
      ),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: cut),
                const SizedBox(width: 14),
                Expanded(flex: 6, child: info),
              ],
            )
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [cut, const SizedBox(height: 10), info]),
    );
  }
}

class _LevelHeader extends StatelessWidget {
  final String lv;
  final int count;
  const _LevelHeader({required this.lv, required this.count});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
    child: Row(
      children: [
        if (lv != 'R0') ...[GradText(convLabel(lv), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(width: 8)],
        Text(
          tr(DialogueService.levelKo[lv] ?? lv),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.sumi),
        ),
        const SizedBox(width: 8),
        Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      ],
    ),
  );
}

/// 회화 목록 맨 위 「⭐ 토크버스 필수 회화」 줄.
class _EssentialRow extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _EssentialRow({required this.count, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('essential-row'),
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: AppColors.beni.withValues(alpha: 0.07),
      border: Border.all(color: AppColors.beni, width: 1.4),
      borderRadius: BorderRadius.circular(14),
      boxShadow: kCardShadow,
    ),
    child: Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        leading: const Text('⭐', style: TextStyle(fontSize: 26)),
        title: Text(
          tr('토크버스 필수 회화'),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.sumi),
        ),
        subtitle: Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const EssentialBadge(),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    ),
  );
}

/// 「★ 필수」 뱃지.
class EssentialBadge extends StatelessWidget {
  const EssentialBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: AppColors.beni, borderRadius: BorderRadius.circular(10)),
    child: Text(
      '★ ${tr('필수')}',
      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  );
}

/// 「토크버스 필수 회화」 편 목록.
class EssentialListScreen extends StatelessWidget {
  const EssentialListScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.washi,
    appBar: AppBar(
      title: Text(
        '⭐ ${tr('토크버스 필수 회화')}',
        style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    // 목록을 연 채로 서버 원고가 새로 오면 다시 그린다
    body: ValueListenableBuilder(valueListenable: DialogueService.instance.revision, builder: (_, _, _) => _EpisodeList(list: DialogueService.instance.essentials())),
  );
}

class _IslandRow extends StatelessWidget {
  final String lv;
  final String island;
  final int count;
  final VoidCallback onTap;
  const _IslandRow({required this.lv, required this.island, required this.count, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: AppColors.washi,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(14),
      boxShadow: kCardShadow,
    ),
    child: Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        leading: Text(DialogueService.islandEmoji[island] ?? '💬', style: const TextStyle(fontSize: 26)),
        title: Text(
          tr(DialogueService.islandKo[island] ?? island),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi),
        ),
        subtitle: Text(trf('{0}편', [count]), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      ),
    ),
  );
}

/// 주제의 편 목록.
class DialogueListScreen extends StatelessWidget {
  final String region;
  final String island;
  const DialogueListScreen({super.key, required this.region, required this.island});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text(
          '${DialogueService.islandEmoji[island] ?? ''} ${tr(DialogueService.islandKo[island] ?? island)} · ${tr(DialogueService.levelKo[region] ?? convLabel(region))}',
          style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      body: ValueListenableBuilder(valueListenable: DialogueService.instance.revision, builder: (_, _, _) => _EpisodeList(list: DialogueService.instance.list(region: region, island: island).where((d) => !d.essential).toList())),
    );
  }
}

/// 편 목록(주제 목록·필수 회화 목록 공용). 필수 편은 「★ 필수」 뱃지.
class _EpisodeList extends StatelessWidget {
  final List<Dialogue> list;
  const _EpisodeList({required this.list});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final d = list[i];
        return Container(
          decoration: BoxDecoration(
            color: AppColors.washi,
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(14),
            boxShadow: kCardShadow,
          ),
          child: Material(
            color: Colors.transparent,
            child: ListTile(
              onTap: () => openPane(context, (_) => DialogueScreen(dialogue: d)),
              leading: Text(d.emoji, style: const TextStyle(fontSize: 24)),
              title: d.essential
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const EssentialBadge(),
                        const SizedBox(height: 3),
                        Text(
                          d.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi),
                        ),
                      ],
                    )
                  : Text(
                      d.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi),
                    ),
              subtitle: Text(
                '${d.isChat ? '💬 ' : ''}${d.sceneShown}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.muted, height: 1.3),
              ),
              trailing: Entitlement.episodeOpen(d) ? Text(trf('{0}턴', [d.turns.length]), style: const TextStyle(fontSize: 11, color: AppColors.muted)) : const LockBadge(),
            ),
          ),
        );
      },
    );
  }
}

/// 편 화면 — 시안 02 만화책 읽기형. 아이패드: 왼쪽 대화 스크립트 + 오른쪽 큰 장면 컷(같은 패널, ▶ 로 순차 재생).
/// 폰: 버블 목록 + 맨 위 「▶ 모든 문장 듣기」(전체 화면 재생).
class DialogueScreen extends StatefulWidget {
  final Dialogue dialogue;
  const DialogueScreen({super.key, required this.dialogue});
  @override
  State<DialogueScreen> createState() => _DialogueScreenState();
}

class _DialogueScreenState extends State<DialogueScreen> {
  Dialogue get d => widget.dialogue;
  bool _logged = false;

  @override
  void initState() {
    super.initState();
    DialogueService.instance.setLastOpened(d.id);
    DialogueAudio.warm();
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  void _openPlay({int at = 0}) => openFull(context, (_) => _PlayFull(dialogue: d, at: at));

  @override
  Widget build(BuildContext context) {
    // 이용권이 필요한 편(`free` 가 없는 편, PAYWALL_SPEC §2) — 숨기지 않고 자물쇠 + 결제 화면. 사면 그 자리에서 열린다.
    return ListenableBuilder(listenable: Entitlement.changes, builder: (context, _) => Entitlement.episodeOpen(d) ? _open(context) : _locked(context));
  }

  Widget _locked(BuildContext context) => Scaffold(
    backgroundColor: AppColors.washi,
    appBar: AppBar(
      title: Text(
        '${d.emoji} ${d.title}',
        style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 40, color: AppColors.beni),
            const SizedBox(height: 10),
            Text(
              trf('{0} 회화는 이용권으로 열려요', [tr(DialogueService.levelKo[d.region] ?? convLabel(d.region))]),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.sumi),
            ),
            const SizedBox(height: 4),
            Text(
              d.sceneShown,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight),
            ),
            const SizedBox(height: 14),
            FilledButton(key: const Key('unlock'), onPressed: () => PaywallScreen.show(context), child: Text(tr('이용권 보기'))),
          ],
        ),
      ),
    ),
  );

  Widget _open(BuildContext context) {
    // 열람 기록 — 잠긴 편은 여기 오지 않고, 이용권을 사서 그 자리에서 열리면 그때 남는다
    if (!_logged) {
      _logged = true;
      Usage.dialogue(d.id);
    }
    final wide = isWide(context);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${d.emoji} ${d.title}',
              style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 2),
            Text(
              '${tr(DialogueService.levelKo[d.region] ?? convLabel(d.region))} · ${tr(DialogueService.islandKo[d.island] ?? d.island)} · ${trf('{0}턴', [d.turns.length])}',
              style: const TextStyle(color: AppColors.muted, fontSize: 10, letterSpacing: 1),
            ),
          ],
        ),
        actions: [
          const StressToggleAction(),
          IconButton(
            tooltip: tr('그림 카드(글자 없이)'),
            icon: const Icon(Icons.style_outlined, color: AppColors.ai),
            onPressed: () => openFull(context, (_) => DialogueCardScreen(dialogue: d)),
          ),
        ],
      ),
      body: wide
          ? EpisodePlayPane(key: ValueKey(d.id), dialogue: d, autoPlay: false)
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _openPlay(),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.beni,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(tr('모든 문장 듣기'), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(d.sceneShown, style: const TextStyle(fontSize: 12, color: AppColors.sumiLight, height: 1.4)),
                ),
                const BrushDivider(height: 2),
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
                    itemCount: d.turns.length,
                    itemBuilder: (context, i) => _Bubble(
                      d: d,
                      t: d.turns[i],
                      onPlayFrom: () => _openPlay(at: i),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _PlayFull extends StatelessWidget {
  final Dialogue dialogue;
  final int at;
  const _PlayFull({required this.dialogue, required this.at});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.washi,
    appBar: AppBar(
      title: Text(
        '${dialogue.emoji} ${dialogue.title}',
        style: const TextStyle(color: AppColors.sumi, fontWeight: FontWeight.w800, fontSize: 15),
      ),
    ),
    body: EpisodePlayPane(dialogue: dialogue, initialIndex: at),
  );
}

class _Bubble extends StatelessWidget {
  final Dialogue d;
  final DialogueTurn t;
  final VoidCallback onPlayFrom;
  const _Bubble({required this.d, required this.t, required this.onPlayFrom});

  @override
  Widget build(BuildContext context) {
    final me = t.speaker == 'A';
    final name = d.speakerName(t.speaker);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: me ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!me) _avatar(name),
          Flexible(
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              decoration: BoxDecoration(
                color: me ? AppColors.beni.withValues(alpha: 0.08) : AppColors.washi,
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(me ? 16 : 4),
                  bottomRight: Radius.circular(me ? 4 : 16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$name${t.at != null ? ' · ${t.at}' : ''}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => DialogueAudio.speak(LearnerPrefs.fill(t.tl).replaceAll(RegExp(r'\([^)]*\)'), ''), gender: LearnerPrefs.voiceGender(t.speaker)),
                        child: const Icon(Icons.volume_up, size: 16, color: AppColors.beni),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: onPlayFrom,
                        child: const Icon(Icons.play_circle_outline, size: 16, color: AppColors.ai),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LemmaText(
                    LearnerPrefs.fill(t.tl),
                    lemmas: t.lemmas,
                    gram: t.gram,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.4),
                  ),
                  if (t.reading.isNotEmpty && t.reading != t.tl)
                    Text(
                      LearnerPrefs.fill(t.reading),
                      style: const TextStyle(fontSize: 12, color: AppColors.ai, fontWeight: FontWeight.w700),
                    ),
                  if (t.rd.isNotEmpty) Text(LearnerPrefs.fill(t.rd, ko: true), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 3),
                  if (UiLang.gloss) Text(LearnerPrefs.fill(t.ko, ko: true), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.35)),
                  if (UiLang.gloss && t.note.isNotEmpty) ...[const SizedBox(height: 4), Text('💡 ${t.note}', style: const TextStyle(fontSize: 11, color: AppColors.beniDeep, height: 1.35))],
                  GramNote(t.gram, size: 11),
                  if (t.stamp != null) Text(t.stamp!, style: const TextStyle(fontSize: 28)),
                ],
              ),
            ),
          ),
          if (me) _avatar(name),
        ],
      ),
    );
  }

  Widget _avatar(String name) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: CircleAvatar(
      radius: 14,
      backgroundColor: AppColors.washiDeep,
      child: Text(
        name.isEmpty ? '?' : name.characters.first,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.sumi),
      ),
    ),
  );
}
