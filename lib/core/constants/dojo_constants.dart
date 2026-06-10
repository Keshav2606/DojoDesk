import 'package:flutter/material.dart';

const double dojoMaxContentWidth = 1180;
const double dojoLargeScreenWidth = 900;

class DojoCopy {
  static const appName = 'Karate Dojo Management';
  static const tagline = 'Discipline. Progress. Legacy.';
  static const dojoName = 'Shito-Ryu Dojo, Pune';
}

class BeltStyle {
  const BeltStyle(this.name, this.color, this.foreground);

  final String name;
  final Color color;
  final Color foreground;
}

const beltStyles = <String, BeltStyle>{
  'White': BeltStyle('White', Color(0xFFF8F5EE), Color(0xFF33302C)),
  'Yellow': BeltStyle('Yellow', Color(0xFFE8C547), Color(0xFF26200E)),
  'Orange': BeltStyle('Orange', Color(0xFFE8893F), Color(0xFF231810)),
  'Green': BeltStyle('Green', Color(0xFF3C7D4A), Colors.white),
  'Blue': BeltStyle('Blue', Color(0xFF315B91), Colors.white),
  'Brown': BeltStyle('Brown', Color(0xFF6D4631), Colors.white),
  'Black': BeltStyle('Black', Color(0xFF171615), Colors.white),
};
