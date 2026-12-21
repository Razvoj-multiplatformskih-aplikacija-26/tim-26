import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:network_status/network_status.dart';
import 'package:network_status/src/network_api.g.dart' as api;

const currentChannel = 'dev.flutter.pigeon.network_status.NetworkApi.current';

void answerCurrent(api.NetworkState state) {
  const codec = api.NetworkApi.pigeonChannelCodec;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMessageHandler(
    currentChannel,
    (message) async => codec.encodeMessage([state]),
  );
  addTearDown(() => messenger.setMockMessageHandler(currentChannel, null));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the current state comes from the host platform', () async {
    answerCurrent(api.NetworkState.offline);

    expect(await ChannelNetworkStatus().current(), Network.offline);
  });

  test('changes repeat nothing and reach every listener', () async {
    final events = StreamController<api.NetworkState>.broadcast();
    final status = ChannelNetworkStatus(events: () => events.stream);
    final first = <Network>[];
    final second = <Network>[];
    status.changes().listen(first.add);
    status.changes().listen(second.add);

    for (final state in [
      api.NetworkState.online,
      api.NetworkState.online,
      api.NetworkState.offline,
      api.NetworkState.online,
    ]) {
      events.add(state);
    }
    await events.close();
    await pumpEventQueue();

    expect(first, [Network.online, Network.offline, Network.online]);
    expect(second, first);
  });

  test('a platform without an implementation answers unknown', () async {
    UnknownNetworkStatus.registerWith();
    addTearDown(() => NetworkPlatform.instance = ChannelNetworkStatus());

    expect(await NetworkPlatform.instance.current(), Network.unknown);
    expect(await NetworkPlatform.instance.changes().isEmpty, isTrue);
  });

  test('a channel without a receiver fails loudly', () async {
    await expectLater(
      ChannelNetworkStatus().current(),
      throwsA(isA<PlatformException>()),
    );
  });
}
