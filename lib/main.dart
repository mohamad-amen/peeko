import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/core/app_router.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/profile/provider/profile_provider.dart';
import 'package:peeko/features/videos/providers/videos_provider.dart';
import 'package:provider/provider.dart';
import 'package:peeko/core/themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupGetIt();
  getIt<LocalStorageService>().getAllData();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<VideosProvider>(
          create: (context) => VideosProvider(),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (context) => ProfileProvider(),
        )
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Peeko',
      theme: appDarkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
