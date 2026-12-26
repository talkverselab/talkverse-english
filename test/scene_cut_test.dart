import 'package:flutter_test/flutter_test.dart';
import 'package:english_universe/services/art_service.dart';
import 'package:english_universe/services/content_sync.dart';
import 'package:english_universe/services/learner_prefs.dart';

void main() {
  List<int> cuts(int total, int c) => [for (var t = 1; t <= total; t++) ArtService.cutNo(t, total, c)];

  test('장면 컷: 대사를 컷 수로 고르게 나눈다', () {
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(12, 4), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(16, 8), [for (var t = 1; t <= 16; t++) (t + 1) ~/ 2]); // 컷이 줄 수의 반이면 두 줄에 한 컷
    expect(cuts(8, 1), everyElement(1));
  });

  test('장면 컷: 빠진 컷은 가까운 컷, 여자판은 여자판 컷 수로', () async {
    final sync = ContentSync.instance;
    final old = sync.sceneIndex;
    addTearDown(() {
      sync.sceneIndex = old;
      LearnerPrefs.gender.value = 'male';
    });
    sync.sceneIndex = {
      'cut_test': {1: 'a1', 2: 'a2', 4: 'a4'},
      'cut_test_f': {1: 'f1', 2: 'f2'},
    };
    Future<String> at(int n) async => (await ArtService.instance.sceneCut('cut_test', n, total: 12))!.split('/').last;
    LearnerPrefs.gender.value = 'male';
    expect(await at(3), 'a1');
    expect(await at(4), 'a2');
    expect(await at(7), 'a2');
    expect(await at(12), 'a4');
    LearnerPrefs.gender.value = 'female';
    expect(await at(6), 'f1');
    expect(await at(7), 'f2');
  });
}
