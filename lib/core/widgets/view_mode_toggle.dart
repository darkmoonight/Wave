import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Library layout: list or grid.
enum LibraryViewMode { list, grid }

/// Icon button that switches between [LibraryViewMode]s.
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final LibraryViewMode mode;
  final ValueChanged<LibraryViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: mode == LibraryViewMode.list ? 'grid' : 'list',
      onPressed: () => onChanged(
        mode == LibraryViewMode.list
            ? LibraryViewMode.grid
            : LibraryViewMode.list,
      ),
      icon: Icon(
        mode == LibraryViewMode.list
            ? IconsaxPlusLinear.element_3
            : IconsaxPlusLinear.row_vertical,
      ),
    );
  }
}
