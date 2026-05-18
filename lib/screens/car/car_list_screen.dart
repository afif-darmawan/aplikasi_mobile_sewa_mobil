import 'package:flutter/material.dart';
import '../../models/car_model.dart';
import '../../services/car_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/car_card.dart';
import '../../widgets/loading_indicator.dart';
import 'car_form_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});
  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final _svc = CarService();
  final _auth = AuthService();
  List<CarModel> _cars = [];
  bool _loading = true, _isAdmin = false;
  String? _error;

  @override
  void initState() { super.initState(); _checkRole(); _load(); }
  Future<void> _checkRole() async { final u = await _auth.getUser(); if (mounted) setState(() => _isAdmin = u?.isAdmin ?? false); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await _svc.getCars(limit: 50);
      if (mounted) { if (r['success'] == true) { setState(() { _cars = _svc.parseCars(r); _loading = false; }); } else { setState(() { _error = r['message'] ?? 'Gagal'; _loading = false; }); } }
    } catch (_) { if (mounted) setState(() { _error = 'Gagal terhubung'; _loading = false; }); }
  }

  Future<void> _delete(CarModel car) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF282828), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Hapus Mobil', style: TextStyle(color: Colors.white)),
      content: Text('Hapus ${car.displayName}?', style: const TextStyle(color: Color(0xFFB3B3B3))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal', style: TextStyle(color: Color(0xFFB3B3B3)))), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus', style: TextStyle(color: Color(0xFFE74C3C))))],
    ));
    if (ok == true) {
      try {
        final r = await _svc.deleteCar(car.id);
        if (mounted) { _snack(r['message'] ?? (r['success'] == true ? 'Dihapus' : 'Gagal'), r['success'] == true); if (r['success'] == true) _load(); }
      } catch (_) { if (mounted) _snack('Error', false); }
    }
  }

  void _snack(String m, bool ok) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m), backgroundColor: ok ? const Color(0xFF1DB954) : const Color(0xFFE74C3C), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), elevation: 0, title: const Text('Kelola Mobil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, iconTheme: const IconThemeData(color: Colors.white)),
      floatingActionButton: _isAdmin ? FloatingActionButton(onPressed: () async { final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CarFormScreen())); if (r == true) _load(); }, backgroundColor: const Color(0xFF1DB954), child: const Icon(Icons.add, color: Colors.white)) : null,
      body: _loading ? const LoadingIndicator(message: 'Memuat mobil...')
          : _error != null ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.error_outline, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), Text(_error!, style: const TextStyle(color: Color(0xFFB3B3B3))), const SizedBox(height: 16), ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)))]))
          : _cars.isEmpty ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.directions_car_outlined, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), const Text('Belum ada mobil', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 16))]))
          : RefreshIndicator(onRefresh: _load, color: const Color(0xFF1DB954), backgroundColor: const Color(0xFF1E1E1E),
              child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: _cars.length, itemBuilder: (_, i) {
                final car = _cars[i];
                return CarCard(car: car, showAdminActions: _isAdmin, onTap: () {},
                  onEdit: () async { final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => CarFormScreen(car: car))); if (r == true) _load(); },
                  onDelete: () => _delete(car));
              })),
    );
  }
}
