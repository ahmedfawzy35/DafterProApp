import 'package:flutter/material.dart';

/// Presentation model representing a single open tab in the System Dashboard.
/// Lives in the PRESENTATION layer — carries a [Widget] view, so it cannot
/// exist in the domain layer.
class DashboardTab {
  final String id;
  final String title;
  final IconData icon;
  final Widget view;

  const DashboardTab({
    required this.id,
    required this.title,
    required this.icon,
    required this.view,
  });
}
