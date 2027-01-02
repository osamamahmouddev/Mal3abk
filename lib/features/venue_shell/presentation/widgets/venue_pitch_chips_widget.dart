import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

import '../../data/models/venue_model.dart';

/// "All pitches" and every pitch of the venue, in one scrolling row. It takes
/// the chips' own height, so nothing is cut on short phones or large text.
class VenuePitchChipsWidget extends StatelessWidget {
  const VenuePitchChipsWidget({
    required this.venue,
    required this.allLabel,
    required this.selectedId,
    required this.onSelected,
    this.padding,
    super.key,
  });

  final VenueModel venue;
  final String allLabel;

  /// Null means all pitches.
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        spacing: 8.w,
        children: [
          for (final (id, label) in [
            (null, allLabel),
            for (final p in venue.pitches) (p.id, p.name),
          ])
            ChoiceChip(
              label: Text(label),
              selected: selectedId == id,
              onSelected: (_) => onSelected(id),
            ),
        ],
      ),
    );
  }
}
