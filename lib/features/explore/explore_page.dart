import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  int _kind = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionData>();
    final want = _kind == 0 ? 'restaurant' : 'event';
    final places = session.places.where((place) => place.kind == want).toList();

    return SafeArea(
      child: !session.catalogReady
          ? const LoadingPane()
          : session.error != null && session.places.isEmpty
              ? ErrorPane(message: session.error!, onRetry: session.refreshCatalog)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    const Text(
                      'Explore',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Restaurants and events around Rajkot, nearest first.',
                      style: TextStyle(color: AppColors.muted, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    SegmentedChoice(
                      labels: const ['Restaurants', 'Events'],
                      index: _kind,
                      onChanged: (value) => setState(() => _kind = value),
                    ),
                    const SizedBox(height: 14),
                    ...places.map(
                      (place) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SoftCard(
                          onTap: () => showPlaceDetail(context, place),
                          child: Row(
                            children: [
                              AccentIcon(
                                icon: place.kind == 'event'
                                    ? Icons.celebration_rounded
                                    : Icons.restaurant_rounded,
                                accent: place.accent,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(place.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${place.tag} · ${place.area}',
                                      style: const TextStyle(color: AppColors.muted),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        RatingLabel(rating: place.rating),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${place.distanceKm.toStringAsFixed(1)} km',
                                          style: const TextStyle(color: AppColors.muted, fontSize: 13),
                                        ),
                                        const Spacer(),
                                        Text(place.price, style: const TextStyle(fontWeight: FontWeight.w800)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

void showPlaceDetail(BuildContext context, Place place) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              place.kind == 'event' ? 'Event' : 'Restaurant',
              style: TextStyle(color: Color(place.accent), fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(place.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('${place.tag} · ${place.area} · ${place.distanceKm.toStringAsFixed(1)} km'),
            const SizedBox(height: 6),
            Text(place.when, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 12),
            Text(place.blurb, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 8),
            Text(place.price, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      );
    },
  );
}
