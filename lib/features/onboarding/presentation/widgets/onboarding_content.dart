import 'package:material_ui/material_ui.dart';
import 'package:wave/core/utils/responsive_utils.dart';
import 'package:wave/features/onboarding/presentation/widgets/onboarding_data.dart';

/// Layout for one onboarding slide's image and text.
class OnboardingContent extends StatelessWidget {
  const OnboardingContent({super.key, required this.data});

  final OnboardingData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveUtils.isMobile(context);
    final padding = ResponsiveUtils.getResponsivePadding(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Image.asset(
            data.image,
            height: isMobile ? 240 : 320,
            cacheWidth:
                ((isMobile ? 240 : 320) *
                        MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: padding * 3),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: padding),
          child: Column(
            children: [
              Text(
                data.title,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: padding * 1.6),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isMobile ? 320 : 400),
                child: Text(
                  data.description,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
