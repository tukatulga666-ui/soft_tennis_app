import 'dart:async';

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'core/navigation/app_router.dart';
import 'providers/app_session.dart';

void main() {
  runApp(const SoftTennisApp());
}

class SoftTennisApp extends StatefulWidget {
  const SoftTennisApp({super.key});

  @override
  State<SoftTennisApp> createState() => _SoftTennisAppState();
}

class _SoftTennisAppState extends State<SoftTennisApp> {
  final _session = AppSession.instance;
  late final _router = createAppRouter(_session);

  @override
  void initState() {
    super.initState();
    unawaited(_session.initialize());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Soft Tennis Admin',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    routerConfig: _router,
  );
}
