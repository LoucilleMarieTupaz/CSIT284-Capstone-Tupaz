import 'package:flutter/material.dart';
import 'package:capstone_tupaz/models/review.dart';
import 'package:capstone_tupaz/models/target.dart';
import 'package:capstone_tupaz/services/review_service.dart';
import 'package:capstone_tupaz/services/target_service.dart';

class EvaluateScreen extends StatefulWidget {
  final VoidCallback onSubmitted;

  const EvaluateScreen({
    super.key,
    required this.onSubmitted,
  });

  @override
  State<EvaluateScreen> createState() => _EvaluateScreenState();
}

class _EvaluateScreenState extends State<EvaluateScreen> {
  final List<String> words = [
    'Tap a star',
    'Poor',
    'Fair',
    'Good',
    'Very good',
    'Excellent',
  ];

  TargetType selectedType = TargetType.teacher;
  Target selected = TargetService.targets.first;

  int rating = 0;
  bool isSubmitting = false;

  final TextEditingController commentController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    TargetService.getTargets().then((loaded) {
      if (!mounted) return;
      final list = loaded.where((t) => t.type == selectedType).toList();
      if (list.isNotEmpty && !list.any((t) => t.id == selected.id)) {
        setState(() {
          selected = list.first;
        });
      } else {
        setState(() {});
      }
    });
  }

  List<Target> get filteredTargets {
    return TargetService.targets
        .where((target) => target.type == selectedType)
        .toList();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  void changeCategory(Set<TargetType> types) {
    if (types.isEmpty) return;

    final newType = types.first;

    final targets = TargetService.targets
        .where((target) => target.type == newType)
        .toList();

    if (targets.isEmpty) return;

    setState(() {
      selectedType = newType;
      selected = targets.first;
      rating = 0;
    });

    commentController.clear();
  }
  void selectTarget(Target target) {
    if (selected.id == target.id) return;

    setState(() {
      selected = target;
      rating = 0;
    });

    commentController.clear();
  }
  Future<void> submit() async {
    setState(() {
      isSubmitting = true;
    });

    try {
      await ReviewService.addReview(
        Review(
          targetId: selected.id,
          rating: rating,
          comment: commentController.text.trim(),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not submit your feedback. Please try again.',
          ),
        ),
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Thank you! Your anonymous feedback was submitted.',
        ),
      ),
    );

    setState(() {
      rating = 0;
      isSubmitting = false;
      commentController.clear();
    });
    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What would you like to evaluate?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 12),

            SegmentedButton<TargetType>(
              segments: const [
                ButtonSegment(
                  value: TargetType.teacher,
                  label: Text('Teachers'),
                  icon: Icon(Icons.person_outline),
                ),
                ButtonSegment(
                  value: TargetType.event,
                  label: Text('Events'),
                  icon: Icon(Icons.event_outlined),
                ),
              ],
              selected: {selectedType},
              onSelectionChanged: changeCategory,
              showSelectedIcon: false,
            ),

            const SizedBox(height: 20),

            Text(
              selectedType == TargetType.teacher
                  ? 'Select a teacher'
                  : 'Select an event',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            for (final target in filteredTargets)
              Card(
                elevation: 0,
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: selected.id == target.id
                    ? Theme.of(context)
                        .colorScheme.primaryContainer
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: selected.id == target.id
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                            .colorScheme.outlineVariant,
                  ),
                ),
                child: ListTile(
                  leading: Icon(
                    selected.id == target.id
                        ? Icons.check_circle
                        : selectedType == TargetType.teacher
                            ? Icons.person_outline
                            : Icons.event_outlined,
                    color: selected.id == target.id
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),

                  title: Text(
                    target.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  subtitle: Text(target.subtitle),

                  trailing: selected.id == target.id
                      ? const Icon(Icons.check)
                      : null,

                  onTap: () => selectTarget(target),
                ),
              ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 12),

            const Text(
              'Your rating',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 1; i <= 5; i++)
                  IconButton(
                    iconSize: 44,
                    color: Colors.amber.shade700,
                    icon: Icon(
                      i <= rating
                          ? Icons.star
                          : Icons.star_border,
                    ),
                    onPressed: () {
                      setState(() {
                        rating = i;
                      });
                    },
                  ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '1 = Poor',
                  style: TextStyle(color: Colors.grey),
                ),

                Text(
                  words[rating],
                  style: const TextStyle(color: Colors.grey),
                ),

                const Text(
                  '5 = Excellent',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Comments (optional)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),
            TextField(
              controller: commentController,
              maxLength: 500,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'What went well? What could improve?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (rating == 0 || isSubmitting)
                    ? null
                    : submit,

                child: Text(
                  isSubmitting
                      ? 'Submitting...'
                      : 'Submit feedback',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}