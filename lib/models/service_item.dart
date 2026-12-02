import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

// Icons the user can choose from (name saved in Firestore → icon shown in app)
const Map<String, IconData> serviceIcons = {
  'hair': Icons.content_cut,
  'face': Icons.face_retouching_natural,
  'nails': Icons.back_hand,
  'makeup': Icons.brush,
  'spa': Icons.spa,
  'massage': Icons.self_improvement,
  'eyes': Icons.remove_red_eye,
  'skincare': Icons.water_drop,
};

const Map<String, String> serviceCategoryLabels = {
  'hair': 'Hair',
  'face': 'Facial',
  'nails': 'Nails',
  'makeup': 'Makeup',
  'spa': 'Spa',
  'massage': 'Massage',
  'eyes': 'Lashes',
  'skincare': 'Skincare',
};

const Map<String, Color> serviceCategoryColors = {
  'hair': Color(0xFF8E5A7A), // mauve
  'face': Color(0xFFD4848C), // rose
  'nails': Color(0xFFC6A26B), // champagne gold
  'makeup': Color(0xFFB5657A), // dusty rose
  'spa': Color(0xFF6B2D5C), // plum
  'massage': Color(0xFF7A9E8E), // sage
  'eyes': Color(0xFF9B4A7F), // berry
  'skincare': Color(0xFFE09A86), // peach
};

class ServiceItem {
  final String id;
  final String title;
  final String description;
  final String iconName;

  ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
  });

  // Get the real icon from its saved name (falls back to spa)
  IconData get icon => serviceIcons[iconName] ?? Icons.spa;

  // Get the category name from the icon name
  String get categoryLabel => serviceCategoryLabels[iconName] ?? 'Service';

  // Get the accent colour for this category
  Color get color => serviceCategoryColors[iconName] ?? const Color(0xFF6B2D5C);

  // Build a ServiceItem from a Firestore document
  factory ServiceItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ServiceItem(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      iconName: (data['iconName'] as String?) ?? 'spa',
    );
  }
}