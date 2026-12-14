import 'package:flutter/material.dart';
import 'package:capstone_tupaz/models/review.dart';
import 'package:capstone_tupaz/models/target.dart';
import 'package:capstone_tupaz/services/review_service.dart';
import 'package:capstone_tupaz/services/target_service.dart';

class _AdminData {
  const _AdminData({required this.reviews, required this.targets});

  final List<Review> reviews;
  final List<Target> targets;
}

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<_AdminData> dataFuture;

  @override
  void initState() {
    super.initState();
    dataFuture = _loadData();
  }

  Future<_AdminData> _loadData() async {
    final results = await Future.wait([
      ReviewService.getReviews(),
      TargetService.getTargets(),
    ]);
    return _AdminData(
      reviews: results[0] as List<Review>,
      targets: results[1] as List<Target>,
    );
  }

  void _reload() {
    setState(() {
      dataFuture = _loadData();
    });
  }

  Target? _findTarget(List<Target> targets, String targetId) {
    for (final target in targets) {
      if (target.id == targetId) return target;
    }
    return null;
  }

  Future<void> _showTargetDialog({Target? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final subtitleController =
        TextEditingController(text: existing?.subtitle ?? '');
    TargetType type = existing?.type ?? TargetType.teacher;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? 'Add Teacher / Event'
                : 'Edit ${existing.typeLabel}',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (existing == null) ...[
                  SegmentedButton<TargetType>(
                    segments: const [
                      ButtonSegment(
                        value: TargetType.teacher,
                        label: Text('Teacher'),
                        icon: Icon(Icons.person_outline),
                      ),
                      ButtonSegment(
                        value: TargetType.event,
                        label: Text('Event'),
                        icon: Icon(Icons.event_outlined),
                      ),
                    ],
                    selected: {type},
                    onSelectionChanged: (selection) {
                      if (selection.isEmpty) return;
                      setDialogState(() => type = selection.first);
                    },
                    showSelectedIcon: false,
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subtitleController,
                  decoration: const InputDecoration(
                    labelText: 'Subject / Description',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                Navigator.of(context).pop(true);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;

    try {
      if (existing == null) {
        await TargetService.addTarget(
          name: nameController.text,
          type: type,
          subtitle: subtitleController.text,
        );
      } else {
        await TargetService.updateTarget(
          Target(
            id: existing.id,
            name: nameController.text.trim(),
            type: type,
            subtitle: subtitleController.text.trim(),
          ),
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? 'Target added.' : 'Target updated.',
          ),
        ),
      );
      _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save target.')),
      );
    }
  }

  Future<void> _confirmDeleteTarget(Target target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Target'),
        content: Text('Remove "${target.name}" from evaluation targets?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await TargetService.deleteTarget(target.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target deleted.')),
      );
      _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete target.')),
      );
    }
  }

  Future<void> _confirmDeleteReview(Review review) async {
    final id = review.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Feedback'),
        content: const Text(
          'Remove this feedback entry from the database?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ReviewService.deleteReview(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Feedback entry deleted.')),
      );
      _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete feedback entry.')),
      );
    }
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_AdminData>(
      future: dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Could not load admin dashboard data.'),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _reload,
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final reviews = snapshot.data?.reviews ?? [];
        final targets = snapshot.data?.targets ?? [];
        final totalRating = reviews.fold<int>(0, (sum, r) => sum + r.rating);
        final avgRating = reviews.isEmpty
            ? '0.00'
            : (totalRating / reviews.length).toStringAsFixed(2);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _reload,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh dashboard',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _statCard('Total Reviews', '${reviews.length}', Icons.reviews_outlined),
                const SizedBox(width: 8),
                _statCard('Overall Avg', avgRating, Icons.star_outline),
                const SizedBox(width: 8),
                _statCard('Targets', '${targets.length}', Icons.groups_outlined),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Manage Teachers & Events',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showTargetDialog(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final target in targets)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    target.type == TargetType.teacher
                        ? Icons.person_outline
                        : Icons.event_outlined,
                  ),
                  title: Text(
                    target.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${target.typeLabel} · ${target.subtitle}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit target',
                        onPressed: () => _showTargetDialog(existing: target),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete target',
                        onPressed: () => _confirmDeleteTarget(target),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Recent Submissions Moderation',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (reviews.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('No feedback submissions yet.')),
                ),
              )
            else
              for (final review in reviews.reversed)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${review.rating}★'),
                    ),
                    title: Text(
                      _findTarget(targets, review.targetId)?.name ??
                          review.targetId,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      review.comment.isEmpty
                          ? '(No written comment)'
                          : review.comment,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete review',
                      onPressed: () => _confirmDeleteReview(review),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
