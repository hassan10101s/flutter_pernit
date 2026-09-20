import 'dart:io';

import 'package:flutter/material.dart';

import '../../design_system/tokens/pernit_colors.dart';

class ConnectivityBanner extends StatefulWidget {
  final Widget child;

  const ConnectivityBanner({super.key, required this.child});

  @override
  State<ConnectivityBanner> createState() => _ConnectivityBannerState();
}

class _ConnectivityBannerState extends State<ConnectivityBanner> {
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    _checkNow();
  }

  Future<void> _checkNow() async {
    try {
      final result = await _hasConnection();
      if (mounted && result != _isConnected) {
        setState(() => _isConnected = result);
      }
    } catch (_) {}
  }

  Future<bool> _hasConnection() async {
    try {
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse('https://clients3.google.com/generate_204'));
      final response = await request.close();
      client.close();
      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!_isConnected)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            color: PernitColors.danger.withValues(alpha: 0.12),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  Icon(Icons.wifi_off_rounded, size: 16, color: PernitColors.danger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'لا يوجد اتصال بالإنترنت',
                      style: TextStyle(fontSize: 13, color: PernitColors.danger),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
