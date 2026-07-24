import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_chrome_cast/discovery.dart';
import 'package:flutter_chrome_cast/entities.dart';
import 'package:flutter_chrome_cast/enums.dart';
import 'package:flutter_chrome_cast/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CastState extends Equatable {
  final List<GoogleCastDevice> devices;
  final GoogleCastConnectState connectionState;
  final String? connectedDeviceName;

  const CastState({
    this.devices = const [],
    this.connectionState = GoogleCastConnectState.disconnected,
    this.connectedDeviceName,
  });

  bool get isConnected => connectionState == GoogleCastConnectState.connected;
  bool get isConnecting => connectionState == GoogleCastConnectState.connecting;

  CastState copyWith({
    List<GoogleCastDevice>? devices,
    GoogleCastConnectState? connectionState,
    String? connectedDeviceName,
    bool clearConnectedDeviceName = false,
  }) =>
      CastState(
        devices: devices ?? this.devices,
        connectionState: connectionState ?? this.connectionState,
        connectedDeviceName: clearConnectedDeviceName ? null : (connectedDeviceName ?? this.connectedDeviceName),
      );

  @override
  List<Object?> get props => [devices, connectionState, connectedDeviceName];
}

class CastController extends Notifier<CastState> {
  StreamSubscription<List<GoogleCastDevice>>? _devicesSub;
  StreamSubscription<GoogleCastSession?>? _sessionSub;

  @override
  CastState build() {
    _devicesSub = GoogleCastDiscoveryManager.instance.devicesStream.listen((devices) {
      state = state.copyWith(devices: devices);
    });

    _sessionSub = GoogleCastSessionManager.instance.currentSessionStream.listen((session) {
      final connectionState = GoogleCastSessionManager.instance.connectionState;
      state = state.copyWith(
        connectionState: connectionState,
        connectedDeviceName: session?.device?.friendlyName,
        clearConnectedDeviceName: session == null,
      );
    });

    ref.onDispose(() {
      _devicesSub?.cancel();
      _sessionSub?.cancel();
    });

    return const CastState();
  }

  Future<void> startDiscovery() => GoogleCastDiscoveryManager.instance.startDiscovery();

  Future<void> stopDiscovery() => GoogleCastDiscoveryManager.instance.stopDiscovery();

  Future<void> connect(GoogleCastDevice device) => GoogleCastSessionManager.instance.startSessionWithDevice(device);

  Future<void> disconnect() => GoogleCastSessionManager.instance.endSessionAndStopCasting();
}

final castControllerProvider = NotifierProvider<CastController, CastState>(CastController.new);
