import 'package:flutter/material.dart';
import '../../models/car_model.dart';
import '../../services/car_service.dart';
import '../../widgets/custom_text_field.dart';

class CarFormScreen extends StatefulWidget {
  final CarModel? car;
  const CarFormScreen({super.key, this.car});

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carService = CarService();
  late TextEditingController _nameCtr, _brandCtr, _modelCtr, _yearCtr;
  late TextEditingController _colorCtr, _platCtr, _priceCtr, _seatsCtr;
  late TextEditingController _descCtr, _imageCtr;

  // Field yang wajib diisi API
  String _transmission = 'manual';
  String _fuelType = 'bensin';
  String _type = 'sedan'; // WAJIB: field 'type' diminta API
  bool _available = true;
  bool _isLoading = false;
  bool get isEdit => widget.car != null;

  @override
  void initState() {
    super.initState();
    final c = widget.car;
    _nameCtr = TextEditingController(text: c?.name ?? '');
    _brandCtr = TextEditingController(text: c?.brand ?? '');
    _modelCtr = TextEditingController(text: c?.model ?? '');
    _yearCtr = TextEditingController(text: c?.year?.toString() ?? '');
    _colorCtr = TextEditingController(text: c?.color ?? '');
    _platCtr = TextEditingController(text: c?.licensePlate ?? '');
    _priceCtr = TextEditingController(text: c?.pricePerDay.toInt().toString() ?? '');
    _seatsCtr = TextEditingController(text: c?.seats?.toString() ?? '4');
    _descCtr = TextEditingController(text: c?.description ?? '');
    _imageCtr = TextEditingController(text: c?.images ?? '');
    if (c != null) {
      _transmission = c.transmission ?? 'manual';
      _fuelType = c.fuel ?? 'bensin';
      _type = c.type ?? 'sedan';
      _available = c.isAvailable;
    }
  }

  @override
  void dispose() {
    for (var c in [
      _nameCtr, _brandCtr, _modelCtr, _yearCtr, _colorCtr,
      _platCtr, _priceCtr, _seatsCtr, _descCtr, _imageCtr
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final data = <String, dynamic>{
        'name': _nameCtr.text.trim(),
        'brand': _brandCtr.text.trim(),
        'model': _modelCtr.text.trim(),
        'year': int.tryParse(_yearCtr.text.trim()) ?? 2024,
        'color': _colorCtr.text.trim(),
        'licensePlate': _platCtr.text.trim(),
        'type': _type,                   // WAJIB diisi API
        'transmission': _transmission,
        'fuel': _fuelType,
        'fuelType': _fuelType,
        'seats': int.tryParse(_seatsCtr.text.trim()) ?? 4,
        'pricePerDay': int.tryParse(_priceCtr.text.trim()) ?? 0,
        'available': _available,
        'isAvailable': _available,
        'description': _descCtr.text.trim(),
      };
      if (_imageCtr.text.trim().isNotEmpty) {
        data['images'] = _imageCtr.text.trim();
        data['image'] = _imageCtr.text.trim();
      }

      Map<String, dynamic> response;
      if (isEdit) {
        response = await _carService.updateCar(widget.car!.id, data);
      } else {
        response = await _carService.createCar(CarModel(
          id: '',
          name: data['name'],
          brand: data['brand'],
          pricePerDay: (data['pricePerDay'] as int).toDouble(),
          model: data['model'],
          type: data['type'],
          year: data['year'],
          color: data['color'],
          licensePlate: data['licensePlate'],
          transmission: data['transmission'],
          fuel: data['fuel'],
          seats: data['seats'],
          isAvailable: data['isAvailable'],
          description: data['description'],
          images: data['images'],
        ));
      }

      if (!mounted) return;
      if (response['success'] == true) {
        _snack(isEdit ? 'Mobil diperbarui!' : 'Mobil berhasil ditambahkan!', true);
        Navigator.pop(context, true);
      } else {
        final errMsg = response['message'] ?? response['error'] ?? 'Gagal menyimpan';
        _snack(errMsg.toString(), false);
      }
    } catch (e) {
      if (mounted) _snack('Kesalahan: $e', false);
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), elevation: 0,
        title: Text(
          isEdit ? 'Edit Mobil' : 'Tambah Mobil',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Informasi Utama ──────────────────────────────────────
            _sectionLabel('Informasi Utama'),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _nameCtr, label: 'Nama Mobil', prefixIcon: Icons.directions_car,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _brandCtr, label: 'Merk', prefixIcon: Icons.branding_watermark,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _modelCtr, label: 'Model', prefixIcon: Icons.model_training)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(
                controller: _yearCtr, label: 'Tahun',
                prefixIcon: Icons.calendar_today, keyboardType: TextInputType.number,
              )),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: CustomTextField(controller: _colorCtr, label: 'Warna', prefixIcon: Icons.palette)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(controller: _platCtr, label: 'Plat Nomor', prefixIcon: Icons.credit_card)),
            ]),
            const SizedBox(height: 24),

            // ── Spesifikasi ──────────────────────────────────────────
            _sectionLabel('Spesifikasi'),
            const SizedBox(height: 12),

            // Tipe Mobil — WAJIB diisi oleh API
            _dropdown(
              'Tipe Mobil *', _type,
              {
                'sedan': 'Sedan',
                'suv': 'SUV',
                'mpv': 'MPV',
                'hatchback': 'Hatchback',
                'pickup': 'Pickup',
                'van': 'Van',
                'truck': 'Truk',
                'sport': 'Sport',
              },
              (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 14),

            Row(children: [
              Expanded(child: _dropdown(
                'Transmisi', _transmission,
                {'manual': 'Manual', 'automatic': 'Otomatis'},
                (v) => setState(() => _transmission = v!),
              )),
              const SizedBox(width: 12),
              Expanded(child: _dropdown(
                'Bahan Bakar', _fuelType,
                {'bensin': 'Bensin', 'diesel': 'Diesel', 'electric': 'Listrik', 'hybrid': 'Hybrid'},
                (v) => setState(() => _fuelType = v!),
              )),
            ]),
            const SizedBox(height: 14),
            CustomTextField(
              controller: _seatsCtr, label: 'Jumlah Kursi',
              prefixIcon: Icons.airline_seat_recline_normal, keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // ── Harga & Ketersediaan ─────────────────────────────────
            _sectionLabel('Harga & Ketersediaan'),
            const SizedBox(height: 12),
            CustomTextField(
              controller: _priceCtr, label: 'Harga/Hari (Rp)',
              prefixIcon: Icons.payments, keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF282828),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Tersedia untuk disewa',
                    style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
                Switch(
                  value: _available,
                  onChanged: (v) => setState(() => _available = v),
                  activeColor: const Color(0xFF1DB954),
                ),
              ]),
            ),
            const SizedBox(height: 24),

            // ── Detail Tambahan ──────────────────────────────────────
            _sectionLabel('Detail Tambahan'),
            const SizedBox(height: 12),
            CustomTextField(controller: _descCtr, label: 'Deskripsi', prefixIcon: Icons.description, maxLines: 3),
            const SizedBox(height: 14),
            CustomTextField(controller: _imageCtr, label: 'URL Gambar (opsional)', prefixIcon: Icons.image),
            const SizedBox(height: 32),

            // ── Tombol Simpan ────────────────────────────────────────
            SizedBox(
              width: double.infinity, height: 52,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
                  : ElevatedButton.icon(
                      onPressed: _save,
                      icon: Icon(isEdit ? Icons.save : Icons.add_circle_outline, color: Colors.white),
                      label: Text(
                        isEdit ? 'Simpan Perubahan' : 'Tambah Mobil',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1DB954),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }

  Widget _sectionLabel(String t) => Text(
    t, style: const TextStyle(color: Color(0xFF1DB954), fontSize: 16, fontWeight: FontWeight.bold),
  );

  Widget _dropdown(String label, String val, Map<String, String> items, ValueChanged<String?> onChanged) {
    final validVal = items.containsKey(val) ? val : items.keys.first;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF282828),
        borderRadius: BorderRadius.circular(30),
      ),
      child: DropdownButtonFormField<String>(
        value: validVal,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          border: InputBorder.none,
          isDense: true,
        ),
        dropdownColor: const Color(0xFF282828),
        style: const TextStyle(color: Colors.white, fontSize: 14),
        icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFFB3B3B3)),
        isExpanded: true,
        items: items.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
        onChanged: onChanged,
      ),
    );
  }
}