import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<SessionData>().bookings;
    return SafeArea(
      child: bookings.isEmpty
          ? const EmptyState(
              icon: Icons.confirmation_number_outlined,
              title: 'No bookings yet',
              message: 'Cabs, bikes, and rooms you confirm will show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              itemCount: bookings.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Text(
                    'Bookings',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  );
                }
                return _BookingCard(booking: bookings[index - 1]);
              },
            ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  IconData get _icon {
    switch (booking.service) {
      case 'bike':
        return Icons.two_wheeler_rounded;
      case 'room':
        return Icons.apartment_rounded;
      default:
        return Icons.local_taxi_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final confirmed = booking.status == 'confirmed';
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_icon, color: AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(booking.itemName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
              StatusPill(status: booking.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(booking.detail, style: const TextStyle(height: 1.35)),
          const SizedBox(height: 6),
          Text(
            '${booking.plan} · ${formatDay(booking.start)}',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(formatRupees(booking.amount), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              if (confirmed)
                TextButton(
                  onPressed: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Cancel this booking?'),
                        content: Text(booking.itemName),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cancel booking')),
                        ],
                      ),
                    );
                    if (yes == true && context.mounted) {
                      await context.read<SessionData>().cancelBooking(booking.id);
                    }
                  },
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
