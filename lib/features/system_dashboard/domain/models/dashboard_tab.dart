import 'package:flutter/material.dart';

class DashboardTab {
  final String id;
  final String title;
  final IconData icon;
  final Widget view;

  DashboardTab({
    required this.id,
    required this.title,
    required this.icon,
    required this.view,
  });
}
