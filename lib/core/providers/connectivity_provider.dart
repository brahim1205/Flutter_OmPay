import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

enum ConnectivityStatus {
  online,
  offline,
  unknown,
}

class ConnectivityNotifier extends StateNotifier<ConnectivityStatus> {
  final Connectivity _connectivity;

  ConnectivityNotifier(this._connectivity) : super(ConnectivityStatus.unknown) {
    _initConnectivity();
    _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _updateConnectionStatus(result);
    } catch (e) {
      state = ConnectivityStatus.unknown;
    }
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    if (results.isEmpty) {
      state = ConnectivityStatus.unknown;
      return;
    }

    final result = results.first;
    switch (result) {
      case ConnectivityResult.wifi:
      case ConnectivityResult.mobile:
      case ConnectivityResult.ethernet:
        state = ConnectivityStatus.online;
        break;
      case ConnectivityResult.none:
        state = ConnectivityStatus.offline;
        break;
      default:
        state = ConnectivityStatus.unknown;
    }
  }

  bool get isOnline => state == ConnectivityStatus.online;
  bool get isOffline => state == ConnectivityStatus.offline;
}

final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, ConnectivityStatus>((ref) {
  final connectivity = Connectivity();
  return ConnectivityNotifier(connectivity);
});