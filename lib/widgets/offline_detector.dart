import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

class OfflineDetector extends StatefulWidget {
  final Widget child;

  const OfflineDetector({super.key, required this.child});

  @override
  State<OfflineDetector> createState() => _OfflineDetectorState();
}

class _OfflineDetectorState extends State<OfflineDetector> {
  bool _isOffline = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _checkStatus();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _checkStatus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }



  Future<void> _checkStatus() async {
    if (kIsWeb) return;
    try {
      final result = await InternetAddress.lookup('google.com');
      final offline = result.isEmpty || result[0].rawAddress.isEmpty;
      if (mounted && _isOffline != offline) {
        setState(() {
          _isOffline = offline;
        });
      }
    } on SocketException catch (_) {
      if (mounted && !_isOffline) {
        setState(() {
          _isOffline = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_isOffline)
          Container(
            width: double.infinity,
            color: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: const Center(
              child: Text(
                'Mode hors-ligne - Vérifiez votre connexion',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
