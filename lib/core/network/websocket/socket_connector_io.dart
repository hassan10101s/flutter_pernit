import 'package:web_socket_channel/io.dart';

// Native clients must send the HTTP origin checked by Django Channels.
IOWebSocketChannel connectErpSocket(Uri uri) {
  final origin = uri.replace(scheme: uri.scheme == 'wss' ? 'https' : 'http').origin;
  return IOWebSocketChannel.connect(uri, headers: {'Origin': origin});
}
