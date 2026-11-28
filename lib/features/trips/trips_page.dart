import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<SessionData>().trips;
    return Scaffold(
      appBar: AppBar(title: const Text('Trip plans')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New trip'),
      ),
      body: trips.isEmpty
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                const Text(
                  'Sketch a weekend before you book the cab and the room.',
                  style: TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                const EmptyState(
                  icon: Icons.map_rounded,
                  title: 'No trips yet',
                  message: 'Start with a suggestion or write your own plan.',
                ),
                const SizedBox(height: 8),
                ..._suggestions.map(
                  (idea) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SoftCard(
                      onTap: () => _openEditor(context, idea: idea),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.route_rounded, color: AppColors.teal),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(idea.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                                Text(
                                  '${idea.destination} · about ${formatRupees(idea.budget)}',
                                  style: const TextStyle(color: AppColors.muted),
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
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: [
                const Text(
                  'Your saved plans. Book the cab and the stay from the home desk when the dates are set.',
                  style: TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const SizedBox(height: 14),
                ...trips.map(
                  (trip) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TripCard(trip: trip),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _openEditor(BuildContext context, { _TripIdea? idea}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TripEditorPage(idea: idea)),
    );
  }
}

class _TripIdea {
  const _TripIdea(this.title, this.destination, this.budget, this.stops);
  final String title;
  final String destination;
  final double budget;
  final List<String> stops;
}

const _suggestions = [
  _TripIdea('Gir weekend', 'Sasan Gir', 9000, ['Devaliya park', 'Gir interpretation zone']),
  _TripIdea('Dwarka and Somnath', 'Dwarka', 14000, ['Dwarkadhish temple', 'Somnath']),
  _TripIdea('Diu week', 'Diu', 18000, ['Nagoa beach', 'Diu fort']),
];

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final TripPlan trip;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(trip.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                onPressed: () async {
                  final yes = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete this trip?'),
                      content: Text(trip.title),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                      ],
                    ),
                  );
                  if (yes == true && context.mounted) {
                    await context.read<SessionData>().deleteTrip(trip.id);
                  }
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          Text(trip.destination, style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(formatRange(trip.start, trip.end), style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 8),
          Text('Budget ${formatRupees(trip.budget)}', style: const TextStyle(fontWeight: FontWeight.w700)),
          if (trip.stops.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: trip.stops
                  .map(
                    (stop) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(stop, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (trip.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(trip.notes, style: const TextStyle(height: 1.35)),
          ],
        ],
      ),
    );
  }
}

class TripEditorPage extends StatefulWidget {
  const TripEditorPage({super.key, this.idea});

  final _TripIdea? idea;

  @override
  State<TripEditorPage> createState() => _TripEditorPageState();
}

class _TripEditorPageState extends State<TripEditorPage> {
  late final TextEditingController _title;
  late final TextEditingController _destination;
  late final TextEditingController _budget;
  late final TextEditingController _stops;
  late final TextEditingController _notes;
  late DateTime _start;
  late DateTime _end;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final idea = widget.idea;
    final today = dateOnly(DateTime.now());
    _title = TextEditingController(text: idea?.title ?? '');
    _destination = TextEditingController(text: idea?.destination ?? '');
    _budget = TextEditingController(text: idea == null ? '' : idea.budget.round().toString());
    _stops = TextEditingController(text: idea?.stops.join(', ') ?? '');
    _notes = TextEditingController();
    _start = today.add(const Duration(days: 1));
    _end = today.add(Duration(days: idea?.title == 'Diu week' ? 7 : 3));
  }

  @override
  void dispose() {
    _title.dispose();
    _destination.dispose();
    _budget.dispose();
    _stops.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pick(bool start) async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _start = dateOnly(picked);
        if (_end.isBefore(_start)) _end = _start;
      } else {
        _end = dateOnly(picked);
      }
    });
  }

  Future<void> _save() async {
    final user = context.read<AuthController>().user;
    if (user == null) return;
    final budget = double.tryParse(_budget.text.trim()) ?? -1;
    if (_title.text.trim().length < 2) {
      setState(() => _error = 'Name the trip.');
      return;
    }
    if (_destination.text.trim().isEmpty) {
      setState(() => _error = 'Add a destination.');
      return;
    }
    if (_end.isBefore(_start)) {
      setState(() => _error = 'The end date is before the start.');
      return;
    }
    if (budget < 0) {
      setState(() => _error = 'Enter a budget in rupees.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final stops = _stops.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    final trip = TripPlan(
      id: 'trip_${DateTime.now().microsecondsSinceEpoch}',
      userId: user.uid,
      title: _title.text.trim(),
      destination: _destination.text.trim(),
      start: _start,
      end: _end,
      budget: budget,
      notes: _notes.text.trim(),
      stops: stops,
      createdAt: DateTime.now(),
    );
    try {
      await context.read<SessionData>().saveTrip(trip);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not save the trip.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan a trip')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Trip name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _destination,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Destination'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(true),
                  child: Text(formatDay(_start)),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('to'),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pick(false),
                  child: Text(formatDay(_end)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Budget (₹)',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _stops,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Stops',
              hintText: 'Comma separated',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Notes', alignLabelWithHint: true),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          PrimaryButton(label: 'Save trip', onPressed: _save, loading: _busy),
        ],
      ),
    );
  }
}
