import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:social_media_recorder/audio_encoder_type.dart';
import 'package:social_media_recorder/screen/social_media_recorder.dart';

void main() {
  const recordChannel = MethodChannel('com.llfbandit.record/messages');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, (_) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(recordChannel, null);
  });

  testWidgets(
      'a lifecycle change followed by a dispose in the same frame does not '
      'use the unmounted context', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SocialMediaRecorder(
          sendRequestFunction: (_, __, ___) {},
          encode: AudioEncoderType.AAC,
          recordIcon: const Icon(Icons.mic),
        ),
      ),
    ));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });
}
