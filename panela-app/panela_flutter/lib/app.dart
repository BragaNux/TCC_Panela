import 'package:flutter/material.dart';

import 'core/navigation/root_shell.dart';
import 'core/theme/app_theme.dart';

class PanelaApp extends StatelessWidget {
  const PanelaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Panela',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const RootShell(),
    );
  }
}
