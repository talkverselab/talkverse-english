import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/app_flavor.dart';
import '../core/l10n.dart';
import '../core/ui_lang.dart';
import 'ui_lang_select_screen.dart';
import '../services/entitlement.dart';
import '../services/account.dart';
import '../services/usage.dart';
import '../widgets/legal_links.dart';
import 'login_screen.dart';
import 'paywall_screen.dart';
import '../core/pane.dart';
import '../core/theme.dart';
import '../services/learner_prefs.dart';
import '../services/tts_service.dart';
import '../widgets/achievement_desk.dart';
import '../widgets/english_decor.dart';
import '../widgets/stress_text.dart';
import '../widgets/app_family.dart';
import '../widgets/stress_toggle.dart';
import 'about_screen.dart';
import 'license_screen.dart';
import 'sync_screen.dart';
import '../services/content_sync.dart';
import '../core/prefs.dart';
import '../embed.dart' show embedded, switchLanguage;

/// 「프로필」 — 성과 · 기록 · 학습자 프로필(이름·성별) · 설정 · 정보(2026-11-07 메뉴 정리).
/// 계정(Talkverse ID 로그인, 선택)·이용권은 맨 위(2026-12-25).
class ProfileScreen extends StatefulWidget {
  final bool embedded; // 「프로필」 탭 안(앱바·스크롤 없이, 바깥 ListView 에 들어감)
  const ProfileScreen({super.key, this.embedded = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((p) {
      if (mounted) setState(() => _version = '${p.version} (${p.buildNumber})');
    });
    Account.user.addListener(_loadUsage);
    _loadUsage();
  }

  UsageSummary? _usage; // 유료 화면 열람률(로그인했고 서버가 답할 때만)
  Future<void> _loadUsage() async {
    final u = Account.signedIn ? await UsageSummary.fetch() : null;
    if (mounted) setState(() => _usage = u);
  }

  @override
  void dispose() {
    Account.user.removeListener(_loadUsage);
    super.dispose();
  }

  /// 로그인 전: 로그인 / 로그인 뒤: 이름·이메일·로그아웃·계정 삭제(스토어 심사 요구). 그 아래 이용권·열람률.
  Widget _accountSection() => ListenableBuilder(
        listenable: Listenable.merge([Account.user, Entitlement.changes]),
        builder: (context, _) {
          final u = Account.user.value, usage = _usage;
          return _SettingsGroup(items: [
            if (u == null)
              _SettingItem(icon: Icons.account_circle_outlined, title: tr('로그인'), subtitle: tr('Talkverse 계정 하나로 모든 앱에서 (선택)'), onTap: () => LoginScreen.open(context))
            else ...[
              _SettingItem(icon: Icons.account_circle, title: (u['display_name'] as String?) ?? tr('이름 없음'), subtitle: (u['email'] as String?) ?? ''),
              _SettingItem(icon: Icons.logout, title: tr('로그아웃'), subtitle: tr('이 기기에서만 로그아웃'), onTap: () => Account.signOut()),
              _SettingItem(icon: Icons.person_remove_outlined, title: tr('계정 삭제'), subtitle: tr('서버의 개인정보 삭제 · 모든 기기 로그아웃'), onTap: () => _confirmDelete(context)),
            ],
            _SettingItem(
              icon: Icons.workspace_premium_outlined,
              title: tr('이용권'),
              subtitle: switch ((AppFlavor.current == AppFlavor.english, Entitlement.owned)) {
                (true, true) => tr('이용 중 — 모든 단계·회화가 열려 있어요'),
                (true, false) => tr('커리큘럼 2단계 이상 · 회화 L2~L4 · 언어감각 S6부터'),
                (false, true) => tr('이용 중 — 모든 연습이 열려 있어요'),
                (false, false) => tr('영어 올인원 — 모든 연습 세트 열기'),
              },
              onTap: () => PaywallScreen.show(context),
            ),
            if (u != null && usage != null)
              _SettingItem(
                icon: Icons.fact_check_outlined,
                title: trf('유료 화면 열람 {0}/{1} ({2}%)', [usage.viewed, usage.total, usage.pct]),
                subtitle: Usage.storeRefundLine,
                onTap: () => Legal.open(Legal.refund),
              ),
          ]);
        },
      );

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('계정을 삭제할까요?')),
        content: Text(tr('Talkverse 계정과 이름·이메일·로그인 정보가 지워지고 모든 기기에서 로그아웃됩니다. 이 기기의 학습 기록은 그대로 남습니다. 되돌릴 수 없습니다.') + '\n\n' + tr('구독은 계정을 지워도 해지되지 않아요. App Store·Google Play 에서 따로 해지해 주세요.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('취소'))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('삭제'), style: const TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Account.deleteAccount();
    } catch (_) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('삭제하지 못했습니다. 네트워크를 확인하고 다시 시도해 주세요.'))));
    }
  }

  Future<void> _resetProgress() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('학습 기록 초기화')),
        content: Text(tr('편 완주·그림 카드 기록을 지웁니다. 되돌릴 수 없어요.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('취소'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('지우기'))),
        ],
      ),
    );
    if (ok != true) return;
    final p = await Prefs.getInstance();
    await p.remove('achievements_v1');
    await p.remove('dialogue_last');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('기록을 지웠어요. 앱을 다시 열면 반영됩니다.'))));
    }
  }

  Future<void> _editName() async {
    final c = TextEditingController(text: LearnerPrefs.name.value);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('이름')),
        content: TextField(controller: c, maxLength: 20, autofocus: true, decoration: InputDecoration(hintText: tr('회화 속 「나」로 나와요'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('취소'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(tr('저장'))),
        ],
      ),
    );
    if (v == null) return;
    await LearnerPrefs.setName(v);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      if (switchLanguage != null) ...[ // 통합 앱(Talkverse) — 「다른 언어 배우기」를 맨 위에(EMBED_GUIDE 6단계)
        _SettingsGroup(items: [_SettingItem(icon: Icons.translate, title: tr('다른 언어 배우기'), subtitle: tr('Talkverse 언어 목록으로'), onTap: switchLanguage)]),
        const SizedBox(height: 18),
      ],
      // 계정(Talkverse ID, 선택)과 이용권 입구(PAYWALL_SPEC §3)
      _accountSection(),
      const SizedBox(height: 18),
      _SectionTitle(tr('성과')),
      const SizedBox(height: 8),
      const AchievementDesk(),
      const SizedBox(height: 18),
      _SectionTitle(tr('기록')),
      const SizedBox(height: 8),
      _SettingsGroup(items: [
        _SettingItem(icon: Icons.restart_alt, title: tr('학습 기록 초기화'), subtitle: tr('편 완주 · 그림 카드 기록 삭제'), onTap: _resetProgress),
      ]),
      const SizedBox(height: 18),
      _SectionTitle(tr('학습자 프로필')),
      const SizedBox(height: 8),
      _SettingsGroup(items: [
        _SettingItem(
          icon: Icons.badge_outlined,
          title: tr('이름'),
          subtitle: LearnerPrefs.name.value.isNotEmpty ? trf('{0} — 회화 속 「나」로 나와요', [LearnerPrefs.name.value]) : tr('없음 — 회화에서 「○○」로 보여요'),
          onTap: _editName,
        ),
        _SettingItem(
          icon: LearnerPrefs.isFemale ? Icons.face_3 : Icons.face,
          title: tr('성별 (「나」의 목소리 · 장면 그림)'),
          subtitle: LearnerPrefs.isFemale ? tr('여성 — 탭하면 남성') : tr('남성 — 탭하면 여성'),
          onTap: () async {
            await LearnerPrefs.setGender(LearnerPrefs.isFemale ? 'male' : 'female');
            if (mounted) setState(() {});
          },
        ),
      ]),
      const SizedBox(height: 18),
      _SectionTitle(tr('설정')),
      _SettingsGroup(items: [
        _SettingItem(icon: Icons.language, title: tr('화면 언어'), subtitle: UiLang.nameOf(UiLang.code), onTap: () => openFull(context, (_) => const UiLangSelectScreen())),
      ]),
      // 「나중에」로 남은 그림 이어 받기 — 다 받았으면 안 보인다(2026-12-25)
      ValueListenableBuilder<SyncProgress>(
        valueListenable: ContentSync.instance.progress,
        builder: (context, _, _) {
          final (n, mb) = ContentSync.instance.estimate;
          if (n == 0) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _SettingsGroup(items: [
              _SettingItem(icon: Icons.download_outlined, title: tr('그림 내려받기'), subtitle: trf('그림 {0}장 · 약 {1}MB', [n, mb]), onTap: () => openFull(context, (_) => const SyncScreen())),
            ]),
          );
        },
      ),
      const SizedBox(height: 8),
      const SizedBox(height: 8),
      _SettingsGroup(items: [
        _SettingItem(
          icon: Icons.record_voice_over,
          title: tr('발음 (미국 · 영국 · 호주)'),
          subtitle: trf('{0} 발음 — 탭하면 {1}', [tr(AccentPrefs.accent.value.label), tr(EnAccent.values[(AccentPrefs.accent.value.index + 1) % EnAccent.values.length].label)]),
          onTap: () async {
            await AccentPrefs.next();
            if (mounted) setState(() {});
            TtsService.instance.speak('Hello! Nice to meet you.');
          },
        ),
        _SettingItem(
          icon: Icons.format_bold,
          title: tr('강세 표시'),
          subtitle: StressPrefs.on.value ? tr('표시 — 탭하면 숨김') : tr('숨김 — 탭하면 표시'),
          onTap: () async {
            await StressToggleAction.toggle(context);
            if (mounted) setState(() {});
          },
        ),
      ]),
      const SizedBox(height: 18),
      if (!embedded && AppFamilyList.visible) ...[ // 통합 앱 안에서는 「다른 언어 배우기」가 그 역할을 한다
        _SectionTitle(tr('앱 가족')),
        const SizedBox(height: 8),
        const AppFamilyList(),
        const SizedBox(height: 10),
      ],
      _SectionTitle(tr('정보')),
      const SizedBox(height: 8),
      _SettingsGroup(items: [
        if (AppFlavor.current == AppFlavor.english)
          _SettingItem(icon: Icons.menu_book_outlined, title: tr('앱 소개'), subtitle: tr('절벽구간 — 단어를 나누는 기준'), onTap: () => openPane(context, (_) => const AboutScreen()))
        else
          _SettingItem(icon: Icons.menu_book_outlined, title: tr('앱 소개'), subtitle: tr(AppFlavor.current.tagline)),
        _SettingItem(icon: Icons.info_outline, title: tr('앱 버전'), subtitle: _version.isEmpty ? '—' : _version),
        _SettingItem(icon: Icons.gavel_outlined, title: tr('라이선스'), subtitle: tr('그림 자료 · 오픈소스'), onTap: () => openPane(context, (_) => const LicenseScreen())),
        _SettingItem(icon: Icons.copyright, title: tr('저작권'), subtitle: '${AppFlavor.current.nameKo} · 2026'),
      ]),
      // 시험 이름을 쓰는 앱(토익·토익스피킹·OPIc)은 주관 기관과 관계없음을 밝힌다(외부 리뷰 12-13)
      if (AppFlavor.current != AppFlavor.english) ...[
        const SizedBox(height: 10),
        Text(tr('TOEIC·TOEIC Speaking·OPIc 은 각 시험 주관 기관의 상표이며, 이 앱은 그 기관과 관계가 없습니다.'),
            key: const Key('exam-disclaimer'), style: const TextStyle(fontSize: 11.5, color: AppColors.muted, height: 1.4)),
      ],
      const SizedBox(height: 20),
      const BrushDivider(),
      const SizedBox(height: 32),
    ];
    if (widget.embedded) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('프로필'))),
      body: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.sumi, letterSpacing: 0.5));
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<_SettingItem> items;
  const _SettingsGroup({required this.items});

  @override
  Widget build(BuildContext context) {
    // ListTile 은 가장 가까운 Material 에 잉크를 그리므로 색 있는 Container 안에서는 Material 로 감싼다
    return Material(
      color: AppColors.washi,
      shape: Border.all(color: AppColors.kin.withValues(alpha: 0.5)),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            ListTile(
              onTap: items[i].onTap,
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.beni.withValues(alpha: 0.1),
                  border: Border.all(color: AppColors.beni, width: 0.8),
                ),
                child: Icon(items[i].icon, color: AppColors.beni, size: 18),
              ),
              title: Text(items[i].title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.sumi)),
              subtitle: Text(items[i].subtitle, style: const TextStyle(color: AppColors.sumiLight, fontSize: 11)),
              trailing: items[i].onTap != null
                  ? const Icon(Icons.chevron_right, color: AppColors.beni, size: 18)
                  : null,
            ),
            if (i < items.length - 1) Container(height: 0.5, color: AppColors.kin.withValues(alpha: 0.3)),
          ],
        ],
      ),
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  const _SettingItem({required this.icon, required this.title, required this.subtitle, this.onTap});
}
