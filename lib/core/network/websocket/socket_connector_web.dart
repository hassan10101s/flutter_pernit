import 'package:web_socket_channel/web_socket_channel.dart';

WebSocketChannel connectErpSocket(Uri uri) => WebSocketChannel.connect(uri);
