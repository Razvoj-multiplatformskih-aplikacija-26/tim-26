import 'dart:async';

import 'network_api.g.dart' as api;

enum Network { online, offline, unknown }

abstract interface class NetworkStatus {
  Future<Network> current();

  Stream<Network> changes();
}

abstract final class NetworkPlatform {
  static NetworkStatus instance = ChannelNetworkStatus();
}

final class ChannelNetworkStatus implements NetworkStatus {
  ChannelNetworkStatus({
    api.NetworkApi? hostApi,
    Stream<api.NetworkState> Function()? events,
  }) : _api = hostApi ?? api.NetworkApi(),
       _events = events ?? api.changes;

  final api.NetworkApi _api;
  final Stream<api.NetworkState> Function() _events;
  Stream<Network>? _changes;

  @override
  Future<Network> current() async => _network(await _api.current());

  @override
  Stream<Network> changes() => _changes ??= _events().map(_network).distinct();

  static Network _network(api.NetworkState state) => switch (state) {
    api.NetworkState.online => Network.online,
    api.NetworkState.offline => Network.offline,
  };
}

final class UnknownNetworkStatus implements NetworkStatus {
  static void registerWith() =>
      NetworkPlatform.instance = UnknownNetworkStatus();

  @override
  Future<Network> current() async => Network.unknown;

  @override
  Stream<Network> changes() => const Stream.empty();
}
