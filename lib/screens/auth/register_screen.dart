import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_text_field.dart';
import '../home/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtr = TextEditingController();
  final _emailCtr = TextEditingController();
  final _passCtr = TextEditingController();
  final _phoneCtr = TextEditingController();
  final _addrCtr = TextEditingController();
  final _auth = AuthService();
  bool _loading = false, _obscure = true;

  @override
  void dispose() { for (var c in [_nameCtr,_emailCtr,_passCtr,_phoneCtr,_addrCtr]) c.dispose(); super.dispose(); }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final res = await _auth.register(name: _nameCtr.text.trim(), email: _emailCtr.text.trim(), password: _passCtr.text, phone: _phoneCtr.text.trim(), address: _addrCtr.text.trim());
      if (!mounted) return;
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text('Registrasi berhasil!'), backgroundColor: const Color(0xFF1DB954), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else { _snack(res['message'] ?? 'Registrasi gagal'); }
    } catch (_) { if (mounted) _snack('Kesalahan koneksi'); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  void _snack(String msg) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: const Color(0xFFE74C3C), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context))),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Buat Akun', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Daftar untuk mulai menyewa mobil', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
          const SizedBox(height: 32),
          CustomTextField(controller: _nameCtr, label: 'Nama Lengkap', prefixIcon: Icons.person_outline, validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : null),
          const SizedBox(height: 16),
          CustomTextField(controller: _emailCtr, label: 'Email', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) { if (v == null || v.isEmpty) return 'Email wajib diisi'; if (!v.contains('@')) return 'Email tidak valid'; return null; }),
          const SizedBox(height: 16),
          CustomTextField(controller: _passCtr, label: 'Password', hint: 'Minimal 6 karakter', prefixIcon: Icons.lock_outline, obscureText: _obscure,
              suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFB3B3B3), size: 20), onPressed: () => setState(() => _obscure = !_obscure)),
              validator: (v) { if (v == null || v.isEmpty) return 'Password wajib diisi'; if (v.length < 6) return 'Minimal 6 karakter'; return null; }),
          const SizedBox(height: 16),
          CustomTextField(controller: _phoneCtr, label: 'No. Telepon (Opsional)', prefixIcon: Icons.phone_outlined, keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          CustomTextField(controller: _addrCtr, label: 'Alamat (Opsional)', prefixIcon: Icons.location_on_outlined, maxLines: 2),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity, height: 52,
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF1DB954)))
                : ElevatedButton(onPressed: _register, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1DB954), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), elevation: 0),
                    child: const Text('Daftar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
          ),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Text('Sudah punya akun? ', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 14)),
            GestureDetector(onTap: () => Navigator.pop(context), child: const Text('Masuk', style: TextStyle(color: Color(0xFF1DB954), fontSize: 14, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 32),
        ])),
      )),
    );
  }
}
