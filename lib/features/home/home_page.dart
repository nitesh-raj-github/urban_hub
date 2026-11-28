import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';
import 'package:urban_hub/features/explore/explore_page.dart';
import 'package:urban_hub/features/fleet/fleet_page.dart';
import 'package:urban_hub/features/jobs/jobs_page.dart';
import 'package:urban_hub/features/rooms/rooms_page.dart';
import 'package:urban_hub/features/search/search_page.dart';
import 'package:urban_hub/features/shell/shell_scope.dart';
import 'package:urban_hub/features/trips/trips_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final session = context.watch<SessionData>();
    final name = user?.name.split(' ').first ?? 'there';
    final nearby = session.places.take(4).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, $name',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Icon(Icons.location_on_rounded, size: 16, color: AppColors.teal),
                        SizedBox(width: 4),
                        Text(AppInfo.city, style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.teal,
                child: Text(
                  (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : 'U',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const DemoBanner(),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SearchPage()),
                );
              },
              child: Ink(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search_rounded, color: AppColors.muted),
                    SizedBox(width: 10),
                    Text('Search stays, places, jobs', style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const _WeeklyBanner(),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _ServiceTile(
                title: 'Cabs',
                subtitle: 'Hourly or weekly',
                icon: Icons.local_taxi_rounded,
                color: const Color(0xFF0E7C72),
                onTap: () => _open(context, const FleetPage.cab()),
              ),
              _ServiceTile(
                title: 'Bikes',
                subtitle: 'Scooter or motorcycle',
                icon: Icons.two_wheeler_rounded,
                color: const Color(0xFF1F6F8B),
                onTap: () => _open(context, const FleetPage.bike()),
              ),
              _ServiceTile(
                title: 'Trip plan',
                subtitle: 'Build an itinerary',
                icon: Icons.map_rounded,
                color: const Color(0xFFC46B2E),
                onTap: () => _open(context, const TripsPage()),
              ),
              _ServiceTile(
                title: 'Rooms',
                subtitle: 'Daily or monthly',
                icon: Icons.apartment_rounded,
                color: const Color(0xFF2F6D4F),
                onTap: () => _open(context, const RoomsPage()),
              ),
              _ServiceTile(
                title: 'Explore',
                subtitle: 'Food and events',
                icon: Icons.restaurant_rounded,
                color: const Color(0xFF6B4C9A),
                onTap: () => ShellScope.of(context).goTo(2),
              ),
              _ServiceTile(
                title: 'Jobs',
                subtitle: 'Search and apply',
                icon: Icons.work_rounded,
                color: const Color(0xFFB5464A),
                onTap: () => _open(context, const JobsPage()),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SectionLabel(
            title: 'Your bookings',
            action: 'See all',
            onAction: () => ShellScope.of(context).goTo(1),
          ),
          if (session.bookings.isEmpty)
            const Text(
              'Nothing booked yet. A cab, a scooter, or a room can start here.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            )
          else
            ...session.bookings.take(2).map(
                  (booking) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _MiniBooking(booking: booking),
                  ),
                ),
          const SizedBox(height: 8),
          const SectionLabel(title: 'Nearby tonight'),
          if (!session.catalogReady)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (session.error != null)
            Text(session.error!, style: const TextStyle(color: AppColors.danger))
          else
            SizedBox(
              height: 148,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: nearby.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final place = nearby[index];
                  return SizedBox(
                    width: 220,
                    child: SoftCard(
                      onTap: () => showPlaceDetail(context, place),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place.kind == 'event' ? 'Event' : 'Restaurant',
                            style: TextStyle(
                              color: Color(place.accent),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            place.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          const Spacer(),
                          Text(
                            '${place.area} · ${place.distanceKm.toStringAsFixed(1)} km',
                            style: const TextStyle(color: AppColors.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }
}

class _WeeklyBanner extends StatelessWidget {
  const _WeeklyBanner();

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const FleetPage.cab()),
      ),
      padding: const EdgeInsets.all(18),
      child: const Row(
        children: [
          AccentIcon(icon: Icons.calendar_month_rounded, accent: 0xFF0E7C72),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly cab hire', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                SizedBox(height: 4),
                Text(
                  'Keep a car and driver for the week, or book by the hour.',
                  style: TextStyle(color: AppColors.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _MiniBooking extends StatelessWidget {
  const _MiniBooking({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(booking.itemName, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  '${booking.plan} · ${formatDay(booking.start)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          Text(formatRupees(booking.amount), style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
