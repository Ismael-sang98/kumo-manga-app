import 'dart:async';

import 'package:manga_app/data/platform/connectivity_adapter.dart';

class StubConnectivityAdapter implements ConnectivityAdapter {
  final StreamController<NetworkStatus> _controller =
      StreamController<NetworkStatus>.broadcast();

  @override
  Future<NetworkStatus> currentStatus() async => NetworkStatus.onlineWifi;

  @override
  Stream<NetworkStatus> get onStatusChanged => _controller.stream;

  @override
  void dispose() {
    _controller.close();
  }
}

ConnectivityAdapter createPlatformConnectivityAdapter() =>
    StubConnectivityAdapter();
