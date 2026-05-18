import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const CustomTextField({super.key, required this.controller, required this.label, this.hint, this.prefixIcon, this.suffixIcon, this.obscureText = false, this.keyboardType, this.validator, this.maxLines = 1, this.readOnly = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller, obscureText: obscureText, keyboardType: keyboardType,
      validator: validator, maxLines: maxLines, readOnly: readOnly, onTap: onTap,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        labelStyle: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 14),
        hintStyle: TextStyle(color: Colors.grey.shade700, fontSize: 14),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: const Color(0xFF1DB954), size: 20) : null,
        suffixIcon: suffixIcon,
        filled: true, fillColor: const Color(0xFF282828),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFF1DB954), width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFFE74C3C))),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFFE74C3C), width: 1.5)),
        errorStyle: const TextStyle(color: Color(0xFFE74C3C)),
      ),
    );
  }
}
