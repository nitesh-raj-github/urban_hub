import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';
import 'package:urban_hub/features/booking/book_page.dart';

class FleetPage extends StatefulWidget {
  const FleetPage.cab({super.key}) : kind = 'cab';
  const FleetPage.bike({super.key}) : kind = 'bike';

  final String kind;

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  int _plan = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionData>();
    final bikes = widget.kind == 'bike';
    final items = bikes ? session.bikes : session.cabs;
    final title = bikes ? 'Bikes' : 'Cabs';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: !session.catalogReady
          ? const LoadingPane()
          : session.error != null && items.isEmpty
              ? ErrorPane(message: session.error!, onRetry: session.refreshCatalog)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      bikes
                          ? 'Self-ride scooters and motorcycles. Helmet included. Hourly or weekly.'
                          : 'A car with a driver, by the hour or kept for the week.',
                      style: const TextStyle(color: AppColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    SegmentedChoice(
                      labels: const ['Hourly', 'Weekly'],
                      index: _plan,
                      onChanged: (value) => setState(() => _plan = value),
                    ),
                    const SizedBox(height: 14),
                    ...items.map((vehicle) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _VehicleCard(
                            vehicle: vehicle,
                            weekly: _plan == 1,
                          ),
                        )),
                  ],
                ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.weekly});

  final Vehicle vehicle;
  final bool weekly;

  @override
  Widget build(BuildContext context) {
    final icon = vehicle.kind == 'bike' ? Icons.two_wheeler_rounded : Icons.local_taxi_rounded;
    return SoftCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BookPage(
              request: bookRequestForVehicle(vehicle),
              initialPlan: weekly ? 1 : 0,
            ),
          ),
        );
      },
      child: Row(
        children: [
          AccentIcon(icon: icon, accent: vehicle.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  '${vehicle.category} · ${vehicle.seats} seats · ${vehicle.fuel}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    RatingLabel(rating: vehicle.rating),
                    const Spacer(),
                    PriceLine(
                      amount: weekly ? vehicle.weeklyRate : vehicle.hourlyRate,
                      unit: weekly ? 'week' : 'hour',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

BookRequest bookRequestForVehicle(Vehicle vehicle) {
  return BookRequest(
    service: vehicle.kind,
    itemId: vehicle.id,
    title: vehicle.name,
    subtitle: '${vehicle.category} · ${vehicle.seats} seats · ${vehicle.fuel}',
    blurb: vehicle.blurb,
    primaryPlan: 'Hourly',
    secondaryPlan: 'Weekly',
    primaryRate: vehicle.hourlyRate,
    secondaryRate: vehicle.weeklyRate,
    primaryUnit: 'hour',
    secondaryUnit: 'week',
    routeMode: vehicle.kind == 'cab' ? 'route' : 'pickup',
    accent: vehicle.accent,
    maxPrimary: 12,
    maxSecondary: 4,
  );
}
