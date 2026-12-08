import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_recorder/provider/sound_record_notifier.dart';

void main() {
  const recordChannel = MethodChannel('com.llfbandit.record/messages');

  setUp(() {
    var recording = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (call) async {
      switch (call.method) {
        case 'isRecording':
          return recording;
        case 'isPaused':
          return false;
        case 'stop':
          await Future<void>.delayed(const Duration(milliseconds: 50));
          recording = false;
          return '/tmp/voice.m4a';
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
  });

  testWidgets('sends the voice message once when finish is called twice',
      (tester) async {
    final sent = <File>[];
    final notifier = SoundRecordNotifier(
      stopRecording: (_) {},
      sendRequestFunction: (file, _, __) => sent.add(file),
      pauseRecording: null,
      resumeRecording: null,
      startRecording: null,
      waveCount: 32,
      buttonPressed: true,
      second: 3,
    );
    await tester.pumpWidget(SizedBox(key: notifier.key));

    await tester.runAsync(() => Future.wait([
          notifier.finishRecording(),
          notifier.finishRecording(),
        ]));

    expect(sent, hasLength(1));
    expect(sent.single.path, '/tmp/voice.m4a');
  });
}
