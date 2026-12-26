import 'package:material_ui/material_ui.dart';

import 'src/state/app_controller.dart';
import 'src/ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  runApp(BuildStudioApp(c: controller));
  // Load settings and probe the SDK after the first frame, so the window
  // appears at once.
  await controller.init();
}
