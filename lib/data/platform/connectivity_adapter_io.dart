import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:manga_app/data/platform/connectivity_adapter.dart';

class IoConnectivityAdapter implements ConnectivityAdapter {
  IoConnectivityAdapter({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final StreamController<NetworkStatus> _controller =
      StreamController<NetworkStatus>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  static NetworkStatus mapResults(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet)) {
      return NetworkStatus.onlineWifi;
    }
    if (results.contains(ConnectivityResult.mobile) ||
        results.contains(ConnectivityResult.vpn) ||
        results.contains(ConnectivityResult.other)) {
      return NetworkStatus.onlineCellular;
    }
    return NetworkStatus.offline;
  }

  @override
  Future<NetworkStatus> currentStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return mapResults(results);
    } catch (_) {
      return NetworkStatus.onlineWifi;
    }
  }

  @override
  Stream<NetworkStatus> get onStatusChanged {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      if (!_controller.isClosed) {
        _controller.add(mapResults(results));
      }
    });
    return _controller.stream;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}

ConnectivityAdapter createPlatformConnectivityAdapter() =>
    IoConnectivityAdapter();
