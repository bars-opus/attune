import 'package:attune/core/widgets/app_content_width.dart';
import 'package:attune/core/widgets/circle_app_bar.dart';
import 'package:attune/core/utils/exports/export_screens.dart';

class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CircleAppBar(
        backgroundColor: Colors.transparent,
        elevation: ElevationTokens.none,
      ),
      body: SafeArea(
        child: AppContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: const AppInfoWidget(),
          ),
        ),
      ),
    );
  }
}
