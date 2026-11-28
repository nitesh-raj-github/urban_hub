import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/bootstrap.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/format.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';
import 'package:urban_hub/features/trips/trips_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final session = context.watch<SessionData>();
    final cloud = context.watch<AppConfig>().firebase;
    if (user == null) return const SizedBox.shrink();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.teal,
                  child: Text(
                    user.name.isEmpty ? 'U' : user.name[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(user.email, style: const TextStyle(color: AppColors.muted)),
                      if (user.phone.isNotEmpty)
                        Text(user.phone, style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SoftCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(cloud ? Icons.cloud_done_rounded : Icons.phone_android_rounded, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cloud
                        ? 'Data is saved in Firebase for ${user.email}.'
                        : 'Demo mode. This account lives on the phone until Firebase is connected.',
                    style: const TextStyle(height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _Stat(label: 'Bookings', value: '${session.activeBookings}'),
              const SizedBox(width: 12),
              _Stat(label: 'Trips', value: '${session.trips.length}'),
              const SizedBox(width: 12),
              _Stat(label: 'Applications', value: '${session.applications.length}'),
            ],
          ),
          const SizedBox(height: 16),
          SoftCard(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TripsPage()),
              );
            },
            padding: const EdgeInsets.all(14),
            child: const Row(
              children: [
                Icon(Icons.map_rounded, color: AppColors.teal),
                SizedBox(width: 12),
                Expanded(child: Text('Trip plans', style: TextStyle(fontWeight: FontWeight.w800))),
                Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionLabel(title: 'Applications'),
          if (session.applications.isEmpty)
            const Text(
              'Jobs you apply to will be listed here.',
              style: TextStyle(color: AppColors.muted, height: 1.4),
            )
          else
            ...session.applications.map(
              (application) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SoftCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(application.jobTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text(application.company, style: const TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 4),
                      Text(
                        'Submitted ${formatDay(application.createdAt)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      if (application.note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(application.note),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthController>().signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SoftCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
