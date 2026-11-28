import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_hub/core/controllers.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/theme.dart';
import 'package:urban_hub/core/widgets.dart';

class JobsPage extends StatefulWidget {
  const JobsPage({super.key});

  @override
  State<JobsPage> createState() => _JobsPageState();
}

class _JobsPageState extends State<JobsPage> {
  final _query = TextEditingController();
  String _type = 'All';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionData>();
    final needle = _query.text.trim().toLowerCase();
    final jobs = session.jobs.where((job) {
      final typeOk = _type == 'All' || job.type == _type;
      final text = '${job.title} ${job.company} ${job.area} ${job.tags.join(' ')}'.toLowerCase();
      final queryOk = needle.isEmpty || text.contains(needle);
      return typeOk && queryOk;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Jobs')),
      body: !session.catalogReady
          ? const LoadingPane()
          : session.error != null && session.jobs.isEmpty
              ? ErrorPane(message: session.error!, onRetry: session.refreshCatalog)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: TextField(
                        controller: _query,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Role, company, or skill',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          for (final type in const ['All', 'Full-time', 'Part-time', 'Internship'])
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(type),
                                selected: _type == type,
                                onSelected: (_) => setState(() => _type = type),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: jobs.isEmpty
                          ? const EmptyState(
                              icon: Icons.work_off_rounded,
                              title: 'No roles match',
                              message: 'Clear the filter or try another word.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                              itemCount: jobs.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final job = jobs[index];
                                final applied = session.appliedTo(job.id);
                                return SoftCard(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => JobDetailPage(job: job),
                                      ),
                                    );
                                  },
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          AccentIcon(icon: Icons.work_rounded, accent: job.accent, size: 46),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(job.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                                                Text(job.company, style: const TextStyle(color: AppColors.muted)),
                                              ],
                                            ),
                                          ),
                                          if (applied)
                                            const Icon(Icons.check_circle_rounded, color: AppColors.teal),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text('${job.type} · ${job.area}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 4),
                                      Text(job.salary, style: const TextStyle(fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 4),
                                      Text(job.posted, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

class JobDetailPage extends StatefulWidget {
  const JobDetailPage({super.key, required this.job});

  final JobPost job;

  @override
  State<JobDetailPage> createState() => _JobDetailPageState();
}

class _JobDetailPageState extends State<JobDetailPage> {
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final user = context.read<AuthController>().user;
    final session = context.read<SessionData>();
    if (user == null || session.appliedTo(widget.job.id)) return;
    setState(() => _busy = true);
    final application = JobApplication(
      id: 'app_${DateTime.now().microsecondsSinceEpoch}',
      userId: user.uid,
      jobId: widget.job.id,
      jobTitle: widget.job.title,
      company: widget.job.company,
      note: _note.text.trim(),
      status: 'submitted',
      createdAt: DateTime.now(),
    );
    try {
      await session.apply(application);
      if (!mounted) return;
      await showNotice(context, 'Application sent to ${widget.job.company}.');
      if (!mounted) return;
      setState(() => _busy = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      await showNotice(context, 'Could not send the application.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final applied = context.watch<SessionData>().appliedTo(job.id);
    return Scaffold(
      appBar: AppBar(title: Text(job.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(job.company, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.teal)),
          const SizedBox(height: 6),
          Text('${job.type} · ${job.area}'),
          const SizedBox(height: 6),
          Text(job.salary, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(job.posted, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: job.tags
                .map(
                  (tag) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.mint,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(tag, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          Text(job.blurb, style: const TextStyle(height: 1.45, fontSize: 16)),
          const SizedBox(height: 18),
          TextField(
            controller: _note,
            enabled: !applied,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note to the employer',
              alignLabelWithHint: true,
              hintText: 'A line about why you fit',
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: applied ? 'Applied' : 'Apply',
            onPressed: applied ? null : _apply,
            loading: _busy,
          ),
        ],
      ),
    );
  }
}
