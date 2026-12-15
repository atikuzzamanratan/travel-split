import 'dart:io';

import 'package:flutter/material.dart';

/// Circular (or custom) trip cover / profile image with letter fallback.
class TripCoverImage extends StatelessWidget {
  const TripCoverImage({
    super.key,
    required this.tripName,
    this.coverImagePath,
    this.radius = 24,
  });

  final String tripName;
  final String? coverImagePath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = coverImagePath;
    final hasFile = path != null && path.isNotEmpty && File(path).existsSync();
    final letter = tripName.trim().isEmpty
        ? '?'
        : tripName.trim().characters.first;

    if (hasFile) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(path)),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
      child: Text(
        letter.toUpperCase(),
        style: TextStyle(fontSize: radius * 0.75, fontWeight: FontWeight.w600),
      ),
    );
  }
}
