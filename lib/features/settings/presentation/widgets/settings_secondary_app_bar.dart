import 'package:material_ui/material_ui.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/widgets/app_back_button.dart';

/// App bar for secondary settings pages.
class SettingsSecondaryAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  /// Creates a [SettingsSecondaryAppBar].
  const SettingsSecondaryAppBar({super.key, required this.title});

  /// The title.
  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  /// Builds the widget subtree.
  Widget build(BuildContext context) => AppBar(
    automaticallyImplyLeading: false,
    centerTitle: true,
    leading: const AppBackButton(),
    title: Text(title, style: ThemeText.appBarTitle(Theme.of(context))),
  );
}
