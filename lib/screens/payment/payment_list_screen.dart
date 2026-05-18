import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/payment_model.dart';
import '../../services/auth_service.dart';
import '../../services/payment_service.dart';
import '../../widgets/loading_indicator.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});
  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  final _svc = PaymentService();
  final _auth = AuthService();
  List<PaymentModel> _list = [];
  bool _loading = true, _isAdmin = false;
  String? _error;
  final _curr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final _df = DateFormat('dd MMM yyyy HH:mm');

  @override
  void initState() { super.initState(); _init(); }
  Future<void> _init() async { final u = await _auth.getUser(); if (mounted) setState(() => _isAdmin = u?.isAdmin ?? false); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await _svc.getPayments(limit: 50);
      if (mounted) { if (r['success'] == true) { setState(() { _list = _svc.parsePayments(r); _loading = false; }); } else { setState(() { _error = r['message'] ?? 'Gagal'; _loading = false; }); } }
    } catch (_) { if (mounted) setState(() { _error = 'Gagal terhubung'; _loading = false; }); }
  }

  Future<void> _verify(String id) async { try { final r = await _svc.verifyPayment(id); if (mounted) { _snack(r['message'] ?? 'OK', r['success'] == true); if (r['success'] == true) _load(); } } catch (_) { if (mounted) _snack('Error', false); } }
  Future<void> _refund(String id) async { try { final r = await _svc.refundPayment(id); if (mounted) { _snack(r['message'] ?? 'OK', r['success'] == true); if (r['success'] == true) _load(); } } catch (_) { if (mounted) _snack('Error', false); } }

  void _snack(String m, bool ok) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: ok ? const Color(0xFF1DB954) : const Color(0xFFE74C3C), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }

  Color _sColor(String s) { switch (s) { case 'verified': return const Color(0xFF1DB954); case 'rejected': return const Color(0xFFE74C3C); case 'refunded': return const Color(0xFFF39C12); default: return const Color(0xFF1DB954); } }
  IconData _sIcon(String s) { switch (s) { case 'verified': return Icons.verified; case 'rejected': return Icons.cancel; case 'refunded': return Icons.undo; default: return Icons.schedule; } }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), elevation: 0, title: const Text('Pembayaran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, iconTheme: const IconThemeData(color: Colors.white)),
      body: _loading ? const LoadingIndicator(message: 'Memuat...')
          : _error != null ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error_outline, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), Text(_error!, style: const TextStyle(color: Color(0xFFB3B3B3))), const SizedBox(height: 16), ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)))]))
          : _list.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.payment, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), const Text('Belum ada pembayaran', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 16))]))
          : RefreshIndicator(onRefresh: _load, color: const Color(0xFF1DB954), child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: _list.length, itemBuilder: (_, i) => _card(_list[i]))),
    );
  }

  Widget _card(PaymentModel p) {
    DateTime? created;
    try { created = DateTime.parse(p.createdAt ?? ''); } catch (_) {}
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF333333), width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF333333), width: 0.5))),
          child: Row(children: [Icon(_sIcon(p.status), color: _sColor(p.status), size: 20), const SizedBox(width: 8), Expanded(child: Text(p.statusLabel, style: TextStyle(color: _sColor(p.status), fontWeight: FontWeight.w600, fontSize: 14))), if (created != null) Text(_df.format(created), style: const TextStyle(color: Color(0xFF666666), fontSize: 11))])),
        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Metode', style: TextStyle(color: Color(0xFF666666), fontSize: 11)), const SizedBox(height: 2), Text(p.methodLabel, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500))]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [const Text('Jumlah', style: TextStyle(color: Color(0xFF666666), fontSize: 11)), const SizedBox(height: 2), Text(_curr.format(p.amount), style: const TextStyle(color: Color(0xFF1DB954), fontSize: 18, fontWeight: FontWeight.bold))]),
          ]),
          if (_isAdmin && p.userName != 'Unknown') ...[const SizedBox(height: 8), Text('Oleh: ${p.userName}', style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12))],
          if (p.notes != null && p.notes!.isNotEmpty) ...[const SizedBox(height: 8), Text('Catatan: ${p.notes}', style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12))],
          if (_isAdmin && p.status == 'pending') ...[const SizedBox(height: 16),
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () => _verify(p.id), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954).withValues(alpha: 0.15), foregroundColor: const Color(0xFF1DB954), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), padding: const EdgeInsets.symmetric(vertical: 10)), child: const Text('Verifikasi', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)))),
              const SizedBox(width: 8),
              Expanded(child: ElevatedButton(onPressed: () => _refund(p.id), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF39C12).withValues(alpha: 0.15), foregroundColor: const Color(0xFFF39C12), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), padding: const EdgeInsets.symmetric(vertical: 10)), child: const Text('Refund', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)))),
            ])],
        ])),
      ]),
    );
  }
}
