import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/network/websocket/socket_connector.dart';

import '../../../core/auth/token_manager.dart';
import '../../../core/config/env_config.dart';
import '../../../core/helpers/json_helpers.dart';
import '../../../core/network/api_constants.dart';
import '../domain/dashboard.dart';

class DashboardRemoteDataSource {
  final Dio _dio;
  final EnvConfig _env;
  final TokenStore _tokens;

  const DashboardRemoteDataSource(this._dio, this._env, this._tokens);

  Future<Map<String, dynamic>> load({Set<DashboardSection>? sections}) async {
    final response = await _dio.get<dynamic>(
      ApiConstants.dashboard,
      queryParameters: {
        if (sections != null)
          'sections': sections.map((section) => section.key).join(','),
      },
    );
    return mapFromResponse(response.data);
  }

  Stream<DashboardSignal> watch() {
    late final StreamController<DashboardSignal> output;
    WebSocketChannel? channel;
    StreamSubscription<dynamic>? messages;
    Timer? heartbeat;
    var cancelled = false;

    Future<void> connect() async {
      try {
        final token = await _tokens.readAccessToken();
        if (cancelled) return;
        if (token == null || token.isEmpty) {
          unawaited(output.close());
          return;
        }
        final socket = connectErpSocket(_socketUri(token));
        channel = socket;
        await socket.ready.timeout(const Duration(seconds: 10));
        if (cancelled) return;

        heartbeat = Timer.periodic(const Duration(seconds: 25), (_) {
          socket.sink.add('{"action":"ping"}');
        });
        messages = socket.stream
            .timeout(const Duration(seconds: 65))
            .listen(
              (message) {
                if (_decode(message) case final signal?) output.add(signal);
              },
              onError: (Object error, StackTrace trace) {
                output.addError(error, trace);
                unawaited(output.close());
              },
              onDone: () => unawaited(output.close()),
              cancelOnError: true,
            );
      } on Object catch (error, trace) {
        if (!cancelled) {
          output.addError(error, trace);
          unawaited(output.close());
        }
      }
    }

    output = StreamController(
      onListen: () => unawaited(connect()),
      onCancel: () async {
        cancelled = true;
        heartbeat?.cancel();
        await messages?.cancel();
        unawaited(channel?.sink.close());
      },
    );
    return output.stream;
  }

  Uri _socketUri(String token) {
    final configured = _env.wsBaseUrl.trim();
    final endpoint = configured.isEmpty ? _env.apiBaseUrl.trim() : configured;
    final base = Uri.parse(
      endpoint.contains('://') ? endpoint : 'http://$endpoint',
    );
    final prod = const {
      'prod',
      'production',
    }.contains(_env.environmentName.toLowerCase());
    return base.replace(
      scheme: prod || base.scheme == 'https' || base.scheme == 'wss'
          ? 'wss'
          : 'ws',
      path: '/ws/dashboard/',
      queryParameters: {'token': token},
    );
  }

  DashboardSignal? _decode(Object? message) {
    if (message is! String) return null;
    final Object? payload;
    try {
      payload = jsonDecode(message);
    } on FormatException {
      return null;
    }
    if (payload is! Map<String, dynamic>) return null;
    final section = DashboardSection.fromKey(payload['section']);
    return switch (payload['type']) {
      'initial' => (ready: true, section: null),
      'update' when section != null => (ready: false, section: section),
      'activity' => (ready: false, section: DashboardSection.activity),
      _ => null,
    };
  }
}
