import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';

class BookPage extends StatefulWidget {
  const BookPage({super.key, required this.request, this.initialPlan = 0});

  final BookRequest request;
  final int initialPlan;

  @override
  State<BookPage> createState() => _BookPageState();
}

class _BookPageState extends State<BookPage> {
  late int _plan = widget.initialPlan;
  int _qty = 1;
  DateTime _start = dateOnly(DateTime.now());
  final _pickup = TextEditingController();
  final _drop = TextEditingController();
  bool _busy = false;
  String? _error;

  BookRequest get request => widget.request;

  @override
  void dispose() {
    _pickup.dispose();
    _drop.dispose();
    super.dispose();
  }

  double get _rate => _plan == 0 ? request.primaryRate : request.secondaryRate;
  String get _unit => _plan == 0 ? request.primaryUnit : request.secondaryUnit;
  String get _planName => _plan == 0 ? request.primaryPlan : request.secondaryPlan;
  int get _max => _plan == 0 ? request.maxPrimary : request.maxSecondary;
  double get _amount => _rate * _qty;

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _start = dateOnly(picked));
  }

  String _detail() {
    final span = plural(_qty, _unit);
    if (request.routeMode == 'route') {
      return '${_pickup.text.trim()} to ${_drop.text.trim()} · $span';
    }
    if (request.routeMode == 'pickup') {
      return 'Pickup ${_pickup.text.trim()} · $span';
    }
    return '${request.subtitle} · $span';
  }

  Future<void> _confirm() async {
    if (request.routeMode == 'route' &&
        (_pickup.text.trim().isEmpty || _drop.text.trim().isEmpty)) {
      setState(() => _error = 'Enter both pickup and drop.');
      return;
    }
    if (request.routeMode == 'pickup' && _pickup.text.trim().isEmpty) {
      setState(() => _error = 'Enter a pickup area.');
      return;
    }
    final user = context.read<AuthController>().user;
    if (user == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final booking = Booking(
      id: 'bk_${DateTime.now().microsecondsSinceEpoch}',
      userId: user.uid,
      service: request.service,
      itemId: request.itemId,
      itemName: request.title,
      plan: _planName,
      start: _start,
      quantity: _qty,
      amount: _amount,
      status: 'confirmed',
      detail: _detail(),
      createdAt: DateTime.now(),
    );
    try {
      await context.read<SessionData>().book(booking);
      if (!mounted) return;
      Navigator.of(context).pop();
      await showNotice(context, '${request.title} is booked.');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not save the booking. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Book ${request.title}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.subtitle, style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 8),
                Text(request.blurb, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SegmentedChoice(
            labels: [request.primaryPlan, request.secondaryPlan],
            index: _plan,
            onChanged: (value) {
              setState(() {
                _plan = value;
                if (_qty > _max) _qty = _max;
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text('Duration', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              _StepperButton(
                icon: Icons.remove_rounded,
                onTap: _qty > 1 ? () => setState(() => _qty -= 1) : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(plural(_qty, _unit), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              _StepperButton(
                icon: Icons.add_rounded,
                onTap: _qty < _max ? () => setState(() => _qty += 1) : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Up to $_max ${_unit}s.',
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_rounded),
            label: Text('Starts ${formatDay(_start)}'),
          ),
          if (request.routeMode != 'none') ...[
            const SizedBox(height: 14),
            TextField(
              controller: _pickup,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: request.routeMode == 'route' ? 'Pickup' : 'Pickup area',
                prefixIcon: const Icon(Icons.trip_origin_rounded),
              ),
            ),
          ],
          if (request.routeMode == 'route') ...[
            const SizedBox(height: 12),
            TextField(
              controller: _drop,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Drop',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
            ),
          ],
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatRupees(_rate)} × $_qty',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                Text(
                  formatRupees(_amount),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Confirm · ${formatRupees(_amount)}',
            onPressed: _confirm,
            loading: _busy,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onTap,
      icon: Icon(icon),
    );
  }
}
