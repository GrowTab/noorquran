import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction over connectivity checks so repositories can decide whether
/// to hit the remote data source or fall back to the local cache.
abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

class NetworkInfoImpl implements NetworkInfo {
  final Connectivity connectivity;

  NetworkInfoImpl(this.connectivity);

  @override
  Future<bool> get isConnected async {
    final results = await connectivity.checkConnectivity();
    return !results.contains(ConnectivityResult.none);
  }

  @override
  Stream<bool> get onConnectivityChanged =>
      connectivity.onConnectivityChanged.map((results) => !results.contains(ConnectivityResult.none));
}
