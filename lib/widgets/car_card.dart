import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/car_model.dart';

class CarCard extends StatelessWidget {
  final CarModel car;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showAdminActions;

  const CarCard({super.key, required this.car, this.onTap, this.onEdit, this.onDelete, this.showAdminActions = false});

  @override
  Widget build(BuildContext context) {
    final curr = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF333333), width: 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: 150, width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              gradient: LinearGradient(colors: [const Color(0xFF1DB954).withValues(alpha: 0.15), const Color(0xFF121212).withValues(alpha: 0.6)]),
            ),
            child: car.images != null && car.images!.isNotEmpty
                ? ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(car.images!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholder()))
                : _placeholder(),
          ),
          Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(car.displayName, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: car.isAvailable ? const Color(0xFF1DB954).withValues(alpha: 0.15) : const Color(0xFFE74C3C).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(car.isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                    style: TextStyle(color: car.isAvailable ? const Color(0xFF1DB954) : const Color(0xFFE74C3C), fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ]),
            if (car.location != null && car.location!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.location_on, size: 13, color: Color(0xFFB3B3B3)),
                const SizedBox(width: 4),
                Text(car.location!, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 12)),
              ]),
            ],
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (car.year != null) _chip(Icons.calendar_today, '${car.year}'),
              if (car.transmission != null) _chip(Icons.settings, car.transmissionLabel),
              if (car.seats != null) _chip(Icons.airline_seat_recline_normal, '${car.seats} Kursi'),
              if (car.fuel != null) _chip(Icons.local_gas_station, car.fuelLabel),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(curr.format(car.pricePerDay), style: const TextStyle(color: Color(0xFF1DB954), fontSize: 19, fontWeight: FontWeight.bold)),
                const Text('/hari', style: TextStyle(color: Color(0xFFB3B3B3), fontSize: 12)),
              ])),
              if (showAdminActions) ...[
                IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, color: Color(0xFFF39C12), size: 20),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFFF39C12).withValues(alpha: 0.1))),
                const SizedBox(width: 8),
                IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: Color(0xFFE74C3C), size: 20),
                    style: IconButton.styleFrom(backgroundColor: const Color(0xFFE74C3C).withValues(alpha: 0.1))),
              ],
            ]),
          ])),
        ]),
      ),
    );
  }

  Widget _placeholder() => Center(child: Icon(Icons.directions_car_rounded, size: 56, color: const Color(0xFF1DB954).withValues(alpha: 0.3)));

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF282828), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: const Color(0xFFB3B3B3)),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(color: Color(0xFFB3B3B3), fontSize: 11)),
      ]),
    );
  }
}
