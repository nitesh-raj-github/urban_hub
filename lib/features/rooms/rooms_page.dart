import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';
import 'package:urban_hub/features/booking/book_page.dart';

class RoomsPage extends StatefulWidget {
  const RoomsPage({super.key});

  @override
  State<RoomsPage> createState() => _RoomsPageState();
}

class _RoomsPageState extends State<RoomsPage> {
  int _plan = 1;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionData>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rooms')),
      body: !session.catalogReady
          ? const LoadingPane()
          : session.error != null && session.rooms.isEmpty
              ? ErrorPane(message: session.error!, onRetry: session.refreshCatalog)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    const Text(
                      'Stay a few nights or take a room for the month. Prices are for the whole place.',
                      style: TextStyle(color: AppColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    SegmentedChoice(
                      labels: const ['Daily', 'Monthly'],
                      index: _plan,
                      onChanged: (value) => setState(() => _plan = value),
                    ),
                    const SizedBox(height: 14),
                    ...session.rooms.map(
                      (room) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _RoomCard(room: room, monthly: _plan == 1),
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  const _RoomCard({required this.room, required this.monthly});

  final RoomListing room;
  final bool monthly;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BookPage(
              request: BookRequest(
                service: 'room',
                itemId: room.id,
                title: room.title,
                subtitle: '${room.type} · ${room.area} · ${room.guests} guests',
                blurb: room.blurb,
                primaryPlan: 'Daily',
                secondaryPlan: 'Monthly',
                primaryRate: room.dailyRate,
                secondaryRate: room.monthlyRate,
                primaryUnit: 'day',
                secondaryUnit: 'month',
                routeMode: 'none',
                accent: room.accent,
                maxPrimary: 30,
                maxSecondary: 6,
              ),
              initialPlan: monthly ? 1 : 0,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AccentIcon(icon: Icons.apartment_rounded, accent: room.accent),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(room.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(
                      '${room.type} · ${room.area}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: room.amenities.map((item) => _Chip(label: item)).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              RatingLabel(rating: room.rating),
              const Spacer(),
              PriceLine(
                amount: monthly ? room.monthlyRate : room.dailyRate,
                unit: monthly ? 'month' : 'day',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
