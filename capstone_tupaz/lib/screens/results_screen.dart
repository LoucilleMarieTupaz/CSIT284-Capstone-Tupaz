import 'package:flutter/material.dart';
import 'package:capstone_tupaz/models/review.dart';
import 'package:capstone_tupaz/models/target.dart';
import 'package:capstone_tupaz/services/review_service.dart';
import 'package:capstone_tupaz/services/target_service.dart';
import 'package:capstone_tupaz/widgets/result_card.dart';

enum ResultFilter {
  all,
  teachers,
  events,
}

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late Future<List<Review>> reviewsFuture;
  ResultFilter selectedFilter = ResultFilter.all;

  @override
  void initState() {
    super.initState();
    reviewsFuture = _load();
  }

  Future<List<Review>> _load() async {
    await TargetService.getTargets();
    return ReviewService.getReviews();
  }

  void reload() {
    setState(() {
      reviewsFuture = _load();
    });
  }

  List<Target> get filteredTargets {
    if (selectedFilter == ResultFilter.teachers) {
      return TargetService.targets
          .where((target) => target.type == TargetType.teacher)
          .toList();
    }

    if (selectedFilter == ResultFilter.events) {
      return TargetService.targets
          .where((target) => target.type == TargetType.event)
          .toList();
    }

    return TargetService.targets;
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Review>>(
      future: reviewsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Could not load results.'),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: reload,
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }

        final reviews = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Feedback Results',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                IconButton(
                  onPressed: reload,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh results',
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<ResultFilter>(
              segments: const [
                ButtonSegment(
                  value: ResultFilter.all,
                  label: Text('All'),
                  icon: Icon(Icons.grid_view),
                ),
                ButtonSegment(
                  value: ResultFilter.teachers,
                  label: Text('Teachers'),
                  icon: Icon(Icons.person_outline),
                ),
                ButtonSegment(
                  value: ResultFilter.events,
                  label: Text('Events'),
                  icon: Icon(Icons.event_outlined),
                ),
              ],

              selected: {selectedFilter},

              onSelectionChanged: (selection) {
                setState(() {
                  selectedFilter = selection.first;
                });
              },

              showSelectedIcon: false,
            ),
            const SizedBox(height: 16),
            if (filteredTargets.isEmpty)
              const Center(
                child: Text('No results found.'),
              ),

            for (final target in filteredTargets)
              ResultCard(
                target: target,

                reviews: reviews
                    .where((review) =>
                        review.targetId == target.id)
                    .toList(),
              ),
          ],
        );
      },
    );
  }
}