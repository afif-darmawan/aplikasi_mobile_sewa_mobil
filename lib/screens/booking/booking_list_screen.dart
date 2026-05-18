import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../widgets/loading_indicator.dart';
import '../payment/payment_form_screen.dart';

class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});
  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  final _svc = BookingService();
  final _auth = AuthService();
  List<BookingModel> _list = [];
  bool _loading = true, _isAdmin = false;
  String? _error;
  final _curr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  final _df = DateFormat('dd MMM yyyy');

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    final u = await _auth.getUser();
    if (mounted) setState(() => _isAdmin = u?.isAdmin ?? false);
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await _svc.getBookings(limit: 50);
      print('BOOKING RESPONSE: $r');
      if (mounted) {
        if (r['success'] == true) { setState(() { _list = _svc.parseBookings(r); _loading = false; }); }
        else { setState(() { _error = r['message'] ?? 'Gagal'; _loading = false; }); }
      }
    } catch (_) { if (mounted) setState(() { _error = 'Gagal terhubung'; _loading = false; }); }
  }

  Future<void> _act(String id, String action) async {
    try {
      Map<String, dynamic> r;
      if (action == 'confirm') { r = await _svc.confirmBooking(id); }
      else if (action == 'complete') { r = await _svc.completeBooking(id); }
      else { r = await _svc.cancelBooking(id); }
      if (mounted) { _snack(r['message'] ?? (r['success'] == true ? 'Berhasil' : 'Gagal'), r['success'] == true); if (r['success'] == true) _load(); }
    } catch (_) { if (mounted) _snack('Kesalahan koneksi', false); }
  }

  void _snack(String m, bool ok) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: ok ? const Color(0xFF1DB954) : const Color(0xFFE74C3C), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }

  Color _sColor(String s) { switch (s) { case 'confirmed': return const Color(0xFF1DB954); case 'completed': return const Color(0xFF1DB954); case 'cancelled': return const Color(0xFFE74C3C); default: return const Color(0xFFF39C12); } }
  IconData _sIcon(String s) { switch (s) { case 'confirmed': return Icons.check_circle; case 'completed': return Icons.done_all; case 'cancelled': return Icons.cancel; default: return Icons.schedule; } }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), elevation: 0, title: const Text('Pemesanan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, iconTheme: const IconThemeData(color: Colors.white)),
      body: _loading ? const LoadingIndicator(message: 'Memuat pesanan...')
          : _error != null ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error_outline, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), Text(_error!, style: const TextStyle(color: Color(0xFFB3B3B3))), const SizedBox(height: 16), ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)))]))
          : _list.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox_outlined, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), const Text('Belum ada pemesanan', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 16))]))
          : RefreshIndicator(onRefresh: _load, color: const Color(0xFF1DB954),
              child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: _list.length, itemBuilder: (_, i) => _card(_list[i]))),
    );
  }

  Widget _card(BookingModel b) {
    DateTime? start, end;
    try { start = DateTime.parse(b.startDate); } catch (_) {}
    try { end = DateTime.parse(b.endDate); } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF333333), width: 0.5)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFF333333), width: 0.5))),
          child: Row(children: [
            Icon(_sIcon(b.status), color: _sColor(b.status), size: 20), const SizedBox(width: 8),
            Expanded(child: Text(b.statusLabel, style: TextStyle(color: _sColor(b.status), fontWeight: FontWeight.w600, fontSize: 14))),
            Text('#${b.id.substring(b.id.length > 6 ? b.id.length - 6 : 0)}', style: const TextStyle(color: Color(0xFF666666), fontSize: 12)),
          ]),
        ),
        Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(b.carName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          if (_isAdmin) ...[const SizedBox(height: 4), Text('Oleh: ${b.userName}', style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12))],
          const SizedBox(height: 12),
          Row(children: [_dateCol('Mulai', start != null ? _df.format(start) : '-'), const SizedBox(width: 24), _dateCol('Selesai', end != null ? _df.format(end) : '-')]),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${b.totalDays ?? '-'} hari', style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 13)),
            Text(_curr.format(b.totalPrice), style: const TextStyle(color: Color(0xFF1DB954), fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          _actions(b),
        ])),
      ]),
    );
  }

  Widget _dateCol(String l, String v) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: const TextStyle(color: Color(0xFF666666), fontSize: 11)), const SizedBox(height: 2), Text(v, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))]);

  Widget _actions(BookingModel b) {
    final a = <Widget>[];
    if (_isAdmin) {
      if (b.status == 'pending') { a.add(_btn('Konfirmasi', const Color(0xFF1DB954), () => _act(b.id, 'confirm'))); a.add(const SizedBox(width: 8)); a.add(_btn('Batalkan', const Color(0xFFE74C3C), () => _act(b.id, 'cancel'))); }
      else if (b.status == 'confirmed') { a.add(_btn('Selesaikan', const Color(0xFF1DB954), () => _act(b.id, 'complete'))); }
    } else {
      // Tombol bayar HANYA muncul jika paymentStatus == 'unpaid'
      if ((b.status == 'pending' || b.status == 'confirmed') && b.paymentStatus == 'unpaid') { 
        a.add(_btn('Bayar', const Color(0xFF1DB954), () async { 
          final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentFormScreen(booking: b))); 
          if (r == true) _load(); 
        })); 
      }
      if (b.status == 'pending') { 
        if (a.isNotEmpty) a.add(const SizedBox(width: 8)); 
        a.add(_btn('Batalkan', const Color(0xFFE74C3C), () => _act(b.id, 'cancel'))); 
      }
    }
    if (a.isEmpty) return const SizedBox.shrink();
    return Row(children: a);
  }

  Widget _btn(String l, Color c, VoidCallback onTap) => Expanded(child: ElevatedButton(onPressed: onTap,
    style: ElevatedButton.styleFrom(backgroundColor: c.withValues(alpha: 0.15), foregroundColor: c, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), padding: const EdgeInsets.symmetric(vertical: 10)),
    child: Text(l, style: TextStyle(fontWeight: FontWeight.w600, color: c, fontSize: 13))));
}