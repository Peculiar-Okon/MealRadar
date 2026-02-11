import '../core.dart';

class MealSquareIcon extends StatelessWidget {
  final String? imageUrl;
  final File? localFile;
  final String category;
  final double size;

  const MealSquareIcon({
    super.key,
    this.imageUrl,
    this.localFile,
    this.category = 'Carbs',
    this.size = 50,
  });

  // Map categories to icons
  IconData getCategoryIcon() {
    switch (category.toLowerCase()) {
      case 'carbs':
        return Icons.rice_bowl;
      case 'protein':
        return Icons.set_meal;
      case 'soups':
        return Icons.ramen_dining;
      case 'stews':
        return Icons.local_dining;
      case 'snacks':
        return Icons.icecream;
      case 'fruits':
        return Icons.apple; // custom icon if available
      case 'extras':
        return Icons.local_cafe;
      default:
        return Icons.restaurant_menu;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.secondary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: localFile != null
            ? Image.file(localFile!, fit: BoxFit.cover)
            : (imageUrl != null && imageUrl!.isNotEmpty)
                ? Image.network(imageUrl!, fit: BoxFit.cover)
                : Icon(getCategoryIcon(), color: AppTheme.primary, size: size * 0.6),
      ),
    );
  }
}
