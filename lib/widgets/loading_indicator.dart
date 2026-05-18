import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? message;
  const LoadingIndicator({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 60, height: 60,
        decoration: BoxDecoration(color: const Color(0xFF282828), borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: const Color(0xFF1DB954).withValues(alpha: 0.15), blurRadius: 20, spreadRadius: 2)]),
        child: const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(strokeWidth: 3, valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1DB954)))),
      ),
      if (message != null) ...[const SizedBox(height: 16), Text(message!, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 14))],
    ]));
  }
}
