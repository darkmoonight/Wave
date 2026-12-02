import 'package:material_ui/material_ui.dart';
import 'package:wave/core/constants/app_constants.dart';
import 'package:wave/core/utils/navigation_helper.dart';
import 'package:wave/core/widgets/artwork_image.dart';
import 'package:wave/core/widgets/modal_sheet_drag_handle.dart';
import 'package:wave/core/utils/responsive_utils.dart';

/// One action row in [showItemActionsSheet].
class ActionTile {
  const ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
}

/// Shows a modal sheet with a header for the item and a list of [actions].
Future<void> showItemActionsSheet({
  required BuildContext context,
  required String title,
  String? subtitle,
  Uri? artworkUri,
  String? artworkId,
  required List<ActionTile> actions,
}) {
  return NavigationHelper.showModalSheet(
    context: context,
    child: SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ModalSheetDragHandle(isMobile: ResponsiveUtils.isMobile(context)),
          ListTile(
            leading: ArtworkImage(
              uri: artworkUri,
              id: artworkId ?? title,
              size: 48,
            ),
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: subtitle == null
                ? null
                : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const Divider(height: 1),
          for (final action in actions)
            ListTile(
              leading: Icon(
                action.icon,
                color: action.isDestructive
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
              title: Text(
                action.label,
                style: TextStyle(
                  color: action.isDestructive
                      ? Theme.of(context).colorScheme.error
                      : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
              onTap: () {
                NavigationHelper.back(context);
                action.onTap();
              },
            ),
          const SizedBox(height: AppConstants.spacingS),
        ],
      ),
    ),
  );
}
