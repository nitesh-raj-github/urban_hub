import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';
import 'package:urban_hub/features/explore/explore_page.dart';
import 'package:urban_hub/features/fleet/fleet_page.dart';
import 'package:urban_hub/features/jobs/jobs_page.dart';
import 'package:urban_hub/features/rooms/rooms_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool _hit(String query, List<String> fields) {
    if (query.isEmpty) return false;
    final needle = query.toLowerCase();
    return fields.any((field) => field.toLowerCase().contains(needle));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionData>();
    final query = _query.text.trim();
    final cabs = session.cabs.where((item) => _hit(query, [item.name, item.category])).toList();
    final bikes = session.bikes.where((item) => _hit(query, [item.name, item.category])).toList();
    final rooms = session.rooms.where((item) => _hit(query, [item.title, item.area, item.type])).toList();
    final places = session.places.where((item) => _hit(query, [item.name, item.area, item.tag, item.kind])).toList();
    final jobs = session.jobs.where((item) => _hit(query, [item.title, item.company, item.area, ...item.tags])).toList();
    final empty = query.isNotEmpty && cabs.isEmpty && bikes.isEmpty && rooms.isEmpty && places.isEmpty && jobs.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            controller: _query,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Try Kalawad, thali, Flutter, Activa',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 16),
          if (query.isEmpty)
            const Text(
              'Search cabs, bikes, rooms, restaurants, events, and jobs.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            ),
          if (empty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matches',
                message: 'Try a neighbourhood, a vehicle, or a job title.',
              ),
            ),
          _ResultBlock(
            title: 'Cabs',
            items: cabs.map((item) => _Result(item.name, item.category, () {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FleetPage.cab()));
            })).toList(),
          ),
          _ResultBlock(
            title: 'Bikes',
            items: bikes.map((item) => _Result(item.name, item.category, () {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FleetPage.bike()));
            })).toList(),
          ),
          _ResultBlock(
            title: 'Rooms',
            items: rooms.map((item) => _Result(item.title, item.area, () {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RoomsPage()));
            })).toList(),
          ),
          _ResultBlock(
            title: 'Places',
            items: places.map((item) => _Result(item.name, '${item.tag} · ${item.area}', () {
              showPlaceDetail(context, item);
            })).toList(),
          ),
          _ResultBlock(
            title: 'Jobs',
            items: jobs.map((item) => _Result(item.title, item.company, () {
              Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => JobDetailPage(job: item)));
            })).toList(),
          ),
        ],
      ),
    );
  }
}

class _Result {
  const _Result(this.title, this.subtitle, this.onTap);
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

class _ResultBlock extends StatelessWidget {
  const _ResultBlock({required this.title, required this.items});

  final String title;
  final List<_Result> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SoftCard(
              onTap: item.onTap,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(item.subtitle, style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
