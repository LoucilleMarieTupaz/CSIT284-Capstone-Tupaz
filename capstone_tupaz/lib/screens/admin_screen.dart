import 'package:flutter/material.dart';
import 'package:capstone_tupaz/data/dummy_data.dart';
import 'package:capstone_tupaz/models/review.dart';
import 'package:capstone_tupaz/models/target.dart';
import 'package:capstone_tupaz/services/review_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late Future<List<Review>> reviewsFuture;

  @override
  void initState() {
    super.initState();
    reviewsFuture = ReviewService.getReviews();
  }

  void _reload() {
    setState(() {
      reviewsFuture = ReviewService.getReviews();
    });
  }

  Target? _findTarget(String targetId) {
    for (final target in dummyTargets) {
      if (target.id == targetId) return target;
    }
    return null;
  }

  Future<void> _confirmDelete(Review review) async {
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
    return FutureBuilder<List<Review>>(
      future: reviewsFuture,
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

        final reviews = snapshot.data ?? [];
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
                _statCard('Targets', '${dummyTargets.length}', Icons.groups_outlined),
              ],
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
                      _findTarget(review.targetId)?.name ?? review.targetId,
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
                      onPressed: () => _confirmDelete(review),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
