import 'package:manga_app/data/platform/connectivity_adapter_stub.dart'
    if (dart.library.io) 'package:manga_app/data/platform/connectivity_adapter_io.dart'
    as impl;

enum NetworkStatus { onlineWifi, onlineCellular, offline }

extension NetworkStatusX on NetworkStatus {
  bool get isOnline => this != NetworkStatus.offline;
  bool get isWifi => this == NetworkStatus.onlineWifi;
}

abstract interface class ConnectivityAdapter {
  Future<NetworkStatus> currentStatus();
  Stream<NetworkStatus> get onStatusChanged;
  void dispose();
}

ConnectivityAdapter createPlatformConnectivityAdapter() =>
    impl.createPlatformConnectivityAdapter();
