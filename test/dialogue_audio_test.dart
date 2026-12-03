import 'package:english_universe/services/dialogue_audio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('음성 목록에서 회화 줄만 글자로 찾고 판(m·f)을 나눈다', () {
    final m = DialogueAudio.parse('{"base":"https://x/","items":['
        '{"episode":"r1_a","turn":1,"voice":"m","key":"audio/en/r1_a/01_m.mp4?v=1","text":"Hi, I’m Alex."},'
        '{"episode":"r1_a","turn":1,"voice":"f","key":"audio/en/r1_a/01_f.mp4?v=1","text":"Hi, I\'m Sara."},'
        '{"episode":"l0_day01","turn":1,"voice":"f","key":"audio/en/l0_day01/01_f.mp4","text":"How are you?"}]}');
    expect(m.length, 2);
    expect(m[DialogueAudio.norm("hi,  I'm ALEX!")], {'m': 'https://x/audio/en/r1_a/01_m.mp4?v=1'});
    expect(m.containsKey(DialogueAudio.norm('How are you?')), false);
  });
}
