import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

class PageBView extends GetView {
  const PageBView({super.key});

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(title: const LegacyText('Page B')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const LegacyText('Welcome to Page B'),
            SizedBox(height: demoScale.height(20)),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const LegacyText('Back to Page A'),
            ),
          ],
        ),
      ),
    );
  }
}
