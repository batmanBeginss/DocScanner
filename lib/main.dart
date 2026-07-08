import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/di/injection_container.dart' as di;
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/documents/presentation/providers/documents_change_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.initDependencies();
  runApp(const StitchScannerApp());
}

class StitchScannerApp extends StatelessWidget {
  const StitchScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Shared across the whole app so Home and Documents can both react
        // when ExportProvider saves a new document.
        ChangeNotifierProvider.value(value: di.sl<DocumentsChangeNotifier>()),
      ],
      child: MaterialApp(
        title: 'QuickScan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}