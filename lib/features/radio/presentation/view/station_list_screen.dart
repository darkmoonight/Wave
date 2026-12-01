import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wave/core/theme/theme_text.dart';
import 'package:wave/core/widgets/app_back_button.dart';
import 'package:wave/domain/entities/radio_station.dart';
import 'package:wave/features/radio/presentation/widgets/station_list_view.dart';

/// Full-screen list of stations backed by [provider].
class StationListScreen extends ConsumerWidget {
  const StationListScreen({
    super.key,
    required this.title,
    required this.provider,
  });

  final String title;
  final FutureProvider<List<RadioStation>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppBackButton(),
        centerTitle: true,
        title: Text(title, style: ThemeText.appBarTitle(Theme.of(context))),
      ),
      body: SafeArea(
        child: StationListView(
          stations: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
