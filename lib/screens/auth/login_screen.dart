import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_text_field.dart';
import 'register_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtr = TextEditingController();
  final _passCtr = TextEditingController();
  final _auth = AuthService();
  bool _loading = false, _obscure = true;
  late AnimationController _animCtrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() { _emailCtr.dispose(); _passCtr.dispose(); _animCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await _auth.login(email: _emailCtr.text.trim(), password: _passCtr.text);
      if (!mounted) return;
      if (res['success'] == true) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        _snack(res['message'] ?? 'Login gagal');
      }
    } catch (_) { if (mounted) _snack('Kesalahan koneksi'); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFFE74C3C), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(child: FadeTransition(opacity: _fade, child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Form(key: _formKey, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          // Logo
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1DB954), Color(0xFF1AA34A)]),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [BoxShadow(color: const Color(0xFF1DB954).withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 2)],
            ),
            child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 24),
          const Text('Sewa Mobil', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Masuk ke akun Anda', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
          const SizedBox(height: 40),
          CustomTextField(controller: _emailCtr, label: 'Email', hint: 'Masukkan email', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress,
              validator: (v) { if (v == null || v.isEmpty) return 'Email wajib diisi'; if (!v.contains('@')) return 'Email tidak valid'; return null; }),
          const SizedBox(height: 16),
          CustomTextField(controller: _passCtr, label: 'Password', hint: 'Masukkan password', prefixIcon: Icons.lock_outline, obscureText: _obscure,
              suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFB3B3B3), size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
              validator: (v) => v == null || v.isEmpty ? 'Password wajib diisi' : null),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity, height: 52,
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
                : ElevatedButton(onPressed: _login,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
                    child: const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Belum punya akun? ', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
            GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text('Daftar', style: TextStyle(color: Color(0xFF1DB954), fontSize: 14, fontWeight: FontWeight.bold))),
          ]),
        ])),
      )))),
    );
  }
}
