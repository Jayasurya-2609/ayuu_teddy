import 'package:flutter/material.dart';

IconData iconFromKey(String key) {
  switch (key) {
    case 'sparkles':
      return Icons.auto_awesome;
    case 'shoe':
      return Icons.directions_run;
    case 'shirt':
      return Icons.checkroom;
    case 'bag':
      return Icons.work_outline;
    case 'devices':
      return Icons.devices_other;
    case 'home':
      return Icons.weekend;
    case 'fitness':
      return Icons.fitness_center;
    case 'star':
      return Icons.star_outline;
    default:
      return Icons.category_outlined;
  }
}











