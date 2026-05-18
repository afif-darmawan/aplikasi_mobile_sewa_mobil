import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/booking_model.dart';
import '../../services/payment_service.dart';
import '../../widgets/custom_text_field.dart';

class PaymentFormScreen extends StatefulWidget {
  final BookingModel booking;
  const PaymentFormScreen({super.key, required this.booking});
  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  final _svc = PaymentService();
  final _bankNameCtr = TextEditingController();
  final _accountNumberCtr = TextEditingController();
  final _transactionIdCtr = TextEditingController();
  final _proofCtr = TextEditingController();
  final _notesCtr = TextEditingController();
  String _method = 'transfer_bank';
  bool _loading = false;
  final _curr =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  @override
  void dispose() {
    _bankNameCtr.dispose();
    _accountNumberCtr.dispose();
    _transactionIdCtr.dispose();
    _proofCtr.dispose();
    _notesCtr.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_method != 'cash' && _bankNameCtr.text.trim().isEmpty) {
      _snack('Nama bank wajib diisi', false);
      return;
    }
    if (_method != 'cash' && _accountNumberCtr.text.trim().isEmpty) {
      _snack('Nomor rekening wajib diisi', false);
      return;
    }

    setState(() => _loading = true);
    try {
      final r = await _svc.createPayment(
        bookingId: widget.booking.id,
        amount: widget.booking.totalPrice,
        method: _method,
        bankName: _bankNameCtr.text.trim(),
        accountNumber: _accountNumberCtr.text.trim(),
        transactionId: _transactionIdCtr.text.trim(),
        proofOfPayment: _proofCtr.text.trim(),
        notes: _notesCtr.text.trim(),
      );
      if (!mounted) return;
      if (r['success'] == true) {
        _snack('Pembayaran berhasil!', true);
        Navigator.pop(context, true);
      } else {
        _snack(r['message'] ?? r['error'] ?? 'Gagal mengirim pembayaran', false);
      }
    } catch (e) {
      if (mounted) _snack('Kesalahan koneksi: $e', false);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String m, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(m),
      backgroundColor:
          ok ? const Color(0xFF1DB954) : const Color(0xFFE74C3C),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  String get _bookingCode {
    final id = widget.booking.id;
    return 'BK-${id.substring(id.length > 8 ? id.length - 8 : 0).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text('Form Pembayaran',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Info Booking ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: const Color(0xFF333333), width: 0.5),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kode Booking: $_bookingCode',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Mobil: ${widget.booking.carName}',
                      style: const TextStyle(
                          color: Color(0xFFB3B3B3), fontSize: 13)),
                  const Divider(color: Color(0xFF333333), height: 24),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Tagihan:',
                            style: TextStyle(
                                color: Color(0xFFB3B3B3), fontSize: 14)),
                        Text(_curr.format(widget.booking.totalPrice),
                            style: const TextStyle(
                                color: Color(0xFF1DB954),
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                      ]),
                ]),
          ),
          const SizedBox(height: 24),

          // ── Metode Pembayaran ─────────────────────────────────────
          const Text('Metode Pembayaran',
              style: TextStyle(
                  color: Color(0xFF1DB954),
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _mCard('transfer_bank', 'Transfer Bank', Icons.account_balance),
          const SizedBox(height: 8),
          _mCard('cash', 'Tunai', Icons.money),
          const SizedBox(height: 24),

          // ── Detail Pembayaran ─────────────────────────────────────
          const Text('Detail Pembayaran',
              style: TextStyle(
                  color: Color(0xFF1DB954),
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Nama Bank
          CustomTextField(
            controller: _bankNameCtr,
            label: _method == 'transfer_bank' ? 'Nama Bank *' : 'Keterangan',
            hint: _method == 'transfer_bank'
                ? 'Contoh: BCA, BRI, Mandiri'
                : 'Opsional',
            prefixIcon: Icons.account_balance,
          ),
          const SizedBox(height: 14),

          if (_method != 'cash') ...[
            // Nomor Rekening
            CustomTextField(
              controller: _accountNumberCtr,
              label: 'Nomor Rekening *',
              hint: 'Masukkan nomor rekening',
              prefixIcon: Icons.tag,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            // ID Transaksi
            CustomTextField(
              controller: _transactionIdCtr,
              label: 'ID Transaksi / Referensi (Opsional)',
              hint: 'Contoh: TRX123456789',
              prefixIcon: Icons.receipt_outlined,
            ),
            const SizedBox(height: 14),
          ],

          // Bukti Pembayaran
          CustomTextField(
            controller: _proofCtr,
            label: 'URL Bukti Pembayaran (Opsional)',
            hint: 'Link screenshot transfer',
            prefixIcon: Icons.link,
          ),
          const SizedBox(height: 14),

          // Catatan
          CustomTextField(
            controller: _notesCtr,
            label: 'Catatan (Opsional)',
            hint: 'Contoh: Pembayaran Rental Mobil',
            prefixIcon: Icons.note_outlined,
            maxLines: 2,
          ),
          const SizedBox(height: 32),

          // ── Tombol Submit ─────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 52,
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF1DB954)))
                : ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.payment, color: Colors.white),
                    label: const Text('Kirim Pembayaran',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DB954),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                  ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _mCard(String val, String label, IconData icon) {
    final sel = _method == val;
    return GestureDetector(
      onTap: () => setState(() {
        _method = val;
        _bankNameCtr.clear();
        _accountNumberCtr.clear();
        _transactionIdCtr.clear();
      }),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: sel
              ? const Color(0xFF1DB954).withValues(alpha: 0.1)
              : const Color(0xFF282828),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: sel ? const Color(0xFF1DB954) : const Color(0xFF333333),
            width: sel ? 1.5 : 0.5,
          ),
        ),
        child: Row(children: [
          Icon(icon,
              color: sel
                  ? const Color(0xFF1DB954)
                  : const Color(0xFFB3B3B3),
              size: 24),
          const SizedBox(width: 12),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                    color: sel ? const Color(0xFF1DB954) : Colors.white,
                    fontSize: 15,
                    fontWeight:
                        sel ? FontWeight.w600 : FontWeight.normal,
                  ))),
          if (sel)
            const Icon(Icons.check_circle,
                color: Color(0xFF1DB954), size: 20),
        ]),
      ),
    );
  }
}