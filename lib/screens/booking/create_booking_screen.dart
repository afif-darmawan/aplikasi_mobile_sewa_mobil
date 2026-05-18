import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/car_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/custom_text_field.dart';

class CreateBookingScreen extends StatefulWidget {
  final CarModel car;
  const CreateBookingScreen({super.key, required this.car});

  @override
  State<CreateBookingScreen> createState() => _CreateBookingScreenState();
}

class _CreateBookingScreenState extends State<CreateBookingScreen> {
  final _bookingService = BookingService();
  final _notesCtr = TextEditingController();
  // WAJIB diisi API: pickupLocation & returnLocation
  final _pickupCtr = TextEditingController();
  final _returnCtr = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  final _df = DateFormat('dd MMM yyyy');
  final _apiDf = DateFormat('yyyy-MM-dd');
  final _curr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  int get _totalDays {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays;
  }

  double get _totalPrice => _totalDays * widget.car.pricePerDay;

  Future<void> _pickStartDate() async {
    final now = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF1DB954), surface: Color(0xFF282828), onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && !_endDate!.isAfter(picked)) _endDate = null;
      });
    }
  }

  Future<void> _pickEndDate() async {
    if (_startDate == null) {
      _snack('Pilih tanggal mulai terlebih dahulu', false);
      return;
    }
    final minEnd = _startDate!.add(const Duration(days: 1));
    final initialDate = (_endDate != null && _endDate!.isAfter(_startDate!)) ? _endDate! : minEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: minEnd,
      lastDate: _startDate!.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF1DB954), surface: Color(0xFF282828), onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => _endDate = picked);
  }

  Future<void> _createBooking() async {
    if (_startDate == null) { _snack('Pilih tanggal mulai sewa', false); return; }
    if (_endDate == null) { _snack('Pilih tanggal selesai sewa', false); return; }
    if (_totalDays <= 0) { _snack('Tanggal selesai harus setelah tanggal mulai', false); return; }
    if (_pickupCtr.text.trim().isEmpty) { _snack('Lokasi pengambilan wajib diisi', false); return; }
    if (_returnCtr.text.trim().isEmpty) { _snack('Lokasi pengembalian wajib diisi', false); return; }

    setState(() => _isLoading = true);
    try {
      final response = await _bookingService.createBooking(
        carId: widget.car.id,
        startDate: _apiDf.format(_startDate!),
        endDate: _apiDf.format(_endDate!),
        pickupLocation: _pickupCtr.text.trim(),
        returnLocation: _returnCtr.text.trim(),
        notes: _notesCtr.text.trim(),
      );

      if (!mounted) return;
      if (response['success'] == true) {
        _snack('Pemesanan berhasil dibuat!', true);
        Navigator.pop(context, true);
      } else {
        final errMsg = response['message'] ?? response['error'] ?? 'Gagal membuat pemesanan';
        _snack(errMsg.toString(), false);
      }
    } catch (e) {
      if (mounted) _snack('Kesalahan koneksi: $e', false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg, bool ok) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: ok ? const Color(0xFF1DB954) : const Color(0xFFE74C3C),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  void dispose() {
    _notesCtr.dispose();
    _pickupCtr.dispose();
    _returnCtr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), elevation: 0,
        title: const Text('Buat Pemesanan',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Info Mobil ───────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF333333), width: 0.5),
            ),
            child: Row(children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: const Color(0xFF1DB954).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.directions_car, color: Color(0xFF1DB954), size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.car.displayName,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${_curr.format(widget.car.pricePerDay)} /hari',
                    style: const TextStyle(color: Color(0xFF1DB954), fontSize: 14, fontWeight: FontWeight.w600)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          // ── Tanggal Sewa ─────────────────────────────────────────
          const Text('Tanggal Sewa',
              style: TextStyle(color: Color(0xFF1DB954), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _dateCard('Mulai', _startDate, _pickStartDate)),
            const SizedBox(width: 12),
            Expanded(child: _dateCard('Selesai', _endDate, _pickEndDate)),
          ]),
          if (_startDate == null) ...[
            const SizedBox(height: 8),
            const Text('* Pilih tanggal mulai terlebih dahulu',
                style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 12)),
          ],
          const SizedBox(height: 24),

          // ── Ringkasan Biaya ──────────────────────────────────────
          if (_totalDays > 0) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF333333), width: 0.5),
              ),
              child: Column(children: [
                _summaryRow('Durasi', '$_totalDays hari'),
                const Divider(color: Color(0xFF333333), height: 24),
                _summaryRow('Harga/hari', _curr.format(widget.car.pricePerDay)),
                const Divider(color: Color(0xFF333333), height: 24),
                _summaryRow('Total', _curr.format(_totalPrice), isBold: true),
              ]),
            ),
            const SizedBox(height: 24),
          ],

          // ── Lokasi — WAJIB diisi API ─────────────────────────────
          const Text('Lokasi',
              style: TextStyle(color: Color(0xFF1DB954), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _pickupCtr,
            label: 'Lokasi Pengambilan *',
            hint: 'Contoh: Jl. Sudirman No. 1, Jakarta',
            prefixIcon: Icons.location_on,
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: _returnCtr,
            label: 'Lokasi Pengembalian *',
            hint: 'Contoh: Jl. Thamrin No. 5, Jakarta',
            prefixIcon: Icons.location_off,
          ),
          const SizedBox(height: 24),

          // ── Catatan ──────────────────────────────────────────────
          const Text('Catatan',
              style: TextStyle(color: Color(0xFF1DB954), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _notesCtr,
            label: 'Catatan Tambahan (Opsional)',
            prefixIcon: Icons.note,
            maxLines: 3,
          ),
          const SizedBox(height: 32),

          // ── Tombol Pesan ─────────────────────────────────────────
          SizedBox(
            width: double.infinity, height: 52,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
                : ElevatedButton.icon(
                    onPressed: _createBooking,
                    icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                    label: const Text('Pesan Sekarang',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1DB954),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 0,
                    ),
                  ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _dateCard(String label, DateTime? date, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF282828),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF333333)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12)),
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.calendar_today, color: Color(0xFF1DB954), size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                date != null ? _df.format(date) : 'Pilih tanggal',
                style: TextStyle(
                  color: date != null ? Colors.white : const Color(0xFFB3B3B3),
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
      Text(value, style: TextStyle(
        color: isBold ? const Color(0xFF1DB954) : Colors.white,
        fontSize: isBold ? 18 : 14,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      )),
    ]);
  }
}