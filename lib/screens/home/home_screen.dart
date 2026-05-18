import 'package:flutter/material.dart';
import '../../models/car_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/car_service.dart';
import '../../widgets/car_card.dart';
import '../../widgets/loading_indicator.dart';
import '../auth/login_screen.dart';
import '../booking/booking_list_screen.dart';
import '../booking/create_booking_screen.dart';
import '../car/car_list_screen.dart';
import '../payment/payment_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;
  UserModel? _user;
  final _auth = AuthService();

  @override
  void initState() { super.initState(); _loadUser(); }

  Future<void> _loadUser() async {
    final u = await _auth.getUser();
    if (mounted) setState(() => _user = u);
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF282828),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Logout', style: TextStyle(color: Colors.white)),
      content: const Text('Yakin ingin keluar?', style: TextStyle(color: Color(0xFFB3B3B3))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal', style: TextStyle(color: Color(0xFFB3B3B3)))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Logout', style: TextStyle(color: Color(0xFFE74C3C)))),
      ],
    ));
    if (ok == true) {
      await _auth.logout();
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = _user?.isAdmin ?? false;
    final pages = <Widget>[
      const _BrowsePage(),
      const BookingListScreen(),
      const PaymentListScreen(),
      if (isAdmin) const CarListScreen(),
      _ProfilePage(user: _user, onLogout: _logout),
    ];
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(Icons.directions_car), label: 'Mobil'),
      const BottomNavigationBarItem(icon: Icon(Icons.book_online), label: 'Pesanan'),
      const BottomNavigationBarItem(icon: Icon(Icons.payment), label: 'Bayar'),
      if (isAdmin) const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
      const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
    ];
    if (_idx >= pages.length) _idx = 0;

    return Scaffold(
      body: IndexedStack(index: _idx, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xFF1E1E1E), border: Border(top: BorderSide(color: Color(0xFF333333), width: 0.5))),
        child: BottomNavigationBar(
          currentIndex: _idx, onTap: (i) => setState(() => _idx = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF1E1E1E),
          selectedItemColor: const Color(0xFF1DB954),
          unselectedItemColor: const Color(0xFFB3B3B3),
          selectedFontSize: 12, unselectedFontSize: 11,
          items: items,
        ),
      ),
    );
  }
}

class _BrowsePage extends StatefulWidget {
  const _BrowsePage();
  @override
  State<_BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<_BrowsePage> {
  final _carService = CarService();
  List<CarModel> _cars = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final r = await _carService.getCars(limit: 50);
      if (mounted) {
        if (r['success'] == true) { setState(() { _cars = _carService.parseCars(r); _loading = false; }); }
        else { setState(() { _error = r['message'] ?? 'Gagal'; _loading = false; }); }
      }
    } catch (_) { if (mounted) setState(() { _error = 'Gagal terhubung'; _loading = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E), elevation: 0, automaticallyImplyLeading: false,
        title: Row(children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1DB954), Color(0xFF1AA34A)]), borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.directions_car, color: Colors.white, size: 20)),
          const SizedBox(width: 12),
          const Text('Sewa Mobil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
        ]),
      ),
      body: _loading ? const LoadingIndicator(message: 'Memuat mobil...')
          : _error != null ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.wifi_off, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16),
              Text(_error!, style: const TextStyle(color: Color(0xFFB3B3B3))), const SizedBox(height: 16),
              ElevatedButton(onPressed: _load, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))), child: const Text('Coba Lagi', style: TextStyle(color: Colors.white))),
            ]))
          : RefreshIndicator(onRefresh: _load, color: const Color(0xFF1DB954), backgroundColor: const Color(0xFF1E1E1E),
              child: _cars.isEmpty
                  ? ListView(children: [SizedBox(height: MediaQuery.of(context).size.height * 0.3), Center(child: Column(children: [Icon(Icons.directions_car_outlined, color: Colors.grey.shade600, size: 64), const SizedBox(height: 16), const Text('Belum ada mobil', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 16))]))])
                  : ListView.builder(padding: const EdgeInsets.all(16), itemCount: _cars.length, itemBuilder: (_, i) {
                      final car = _cars[i];
                      return CarCard(car: car, onTap: car.isAvailable ? () async {
                        final r = await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateBookingScreen(car: car)));
                        if (r == true) _load();
                      } : null);
                    }),
            ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  final UserModel? user;
  final VoidCallback onLogout;
  const _ProfilePage({required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), elevation: 0, title: const Text('Profil', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), centerTitle: true, automaticallyImplyLeading: false),
      body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
        const SizedBox(height: 20),
        Container(width: 90, height: 90,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF1DB954), Color(0xFF1AA34A)]),
            borderRadius: BorderRadius.circular(45),
            boxShadow: [BoxShadow(color: const Color(0xFF1DB954).withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2)],
          ),
          child: Center(child: Text((user?.name ?? 'U').substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold))),
        ),
        const SizedBox(height: 20),
        Text(user?.name ?? 'User', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(user?.email ?? '', style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: (user?.isAdmin ?? false) ? const Color(0xFFF39C12).withValues(alpha: 0.15) : const Color(0xFF1DB954).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20)),
          child: Text((user?.isAdmin ?? false) ? 'Admin' : 'User',
            style: TextStyle(color: (user?.isAdmin ?? false) ? const Color(0xFFF39C12) : const Color(0xFF1DB954), fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 40),
        if (user?.phone != null && user!.phone!.isNotEmpty) _info(Icons.phone, 'Telepon', user!.phone!),
        if (user?.address != null && user!.address!.isNotEmpty) _info(Icons.location_on, 'Alamat', user!.address!),
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, height: 52, child: ElevatedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout, color: Color(0xFFE74C3C)),
          label: const Text('Logout', style: TextStyle(color: Color(0xFFE74C3C), fontSize: 16, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE74C3C).withValues(alpha: 0.1), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
        )),
      ])),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF333333), width: 0.5)),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF1DB954), size: 20), const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 11)), const SizedBox(height: 2),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ]),
      ]),
    );
  }
}
