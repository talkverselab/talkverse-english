import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:english_universe/services/art_service.dart';

void main() {
  test('낱말 그림: 그림이 없는 낱말에 순위가 같은 다른 그림을 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'hamburger', 'rank': 1, 'key_512': 'h.webp'},
          {'word': 'name', 'rank': 2, 'key_512': 'n.webp'},
        ],
      }));
    expect(await art.urlFor('hamburger'), 'https://x/art/h.webp');
    expect(await art.urlFor('the'), isNull);
    expect(art.hasArt('the'), isFalse);
    // 대사의 {name} 자리는 낱말 name 이 아니다
    expect(await art.urlInText('{name}.'), isNull);
    expect((await art.urlInText('What is your name, {name}?'))?.key, 'name');
  });
}
