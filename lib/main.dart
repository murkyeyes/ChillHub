import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:path_provider_android/path_provider_android.dart';
import 'app/app_controller.dart';
import 'data/database.dart';
import 'data/news_repository.dart';
import 'playback/playback_controller.dart';
import 'ui/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // AudioService supplies its own engine. Register the Dart-only Android
  // path provider before background audio or image caches request directories.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    PathProviderAndroid.registerWith();
  }
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<(AppController, PlaybackController)> _startup;
  @override
  void initState() {
    super.initState();
    _startup = _init();
  }

  Future<(AppController, PlaybackController)> _init() async {
    if (!kIsWeb) {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'vn.chillhub.audio',
        androidNotificationChannelName: 'Nhạc ChillHub',
        androidNotificationOngoing: true,
      );
    }
    final db = await AppDatabase.open();
    final app = AppController(db, NewsRepository(db));
    await app.init();
    final playback = PlaybackController(db);
    playback.onHistory = app.reloadPersonal;
    await playback.init(app.content);
    return (app, playback);
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<(AppController, PlaybackController)>(
    future: _startup,
    builder: (context, snapshot) {
      if (snapshot.hasError && kDebugMode) {
        debugPrint('ChillHub startup failed: ${snapshot.error}');
      }
      if (snapshot.hasData) {
        final (app, playback) = snapshot.data!;
        return MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: app),
            ChangeNotifierProvider.value(value: playback),
          ],
          child: const ChillHubApp(),
        );
      }
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Chưa khởi động được ChillHub. Dữ liệu của bạn chưa bị xóa.',
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => setState(() => _startup = _init()),
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    },
  );
}

ThemeData appTheme(bool dark) {
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xffa78bfa),
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  final scheme = base.copyWith(
    primary: dark ? const Color(0xffa78bfa) : const Color(0xff6941a5),
    onPrimary: dark ? const Color(0xff171329) : Colors.white,
    surface: dark ? const Color(0xff111827) : const Color(0xfff8fafc),
    onSurface: dark ? const Color(0xfff9fafb) : const Color(0xff111827),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
  );
}

class ChillHubApp extends StatelessWidget {
  const ChillHubApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ChillHub',
    debugShowCheckedModeBanner: false,
    locale: const Locale('vi'),
    supportedLocales: const [Locale('vi'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: appTheme(false),
    darkTheme: appTheme(true),
    themeMode: context.watch<AppController>().dark
        ? ThemeMode.dark
        : ThemeMode.light,
    home: context.watch<AppController>().onboarded
        ? const AppShell()
        : const OnboardingScreen(),
  );
}
