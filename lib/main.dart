import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/about/about_screen.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/collection/trip_repository.dart';
import 'features/collection/trips_model.dart';
import 'features/collection/trips_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/settings/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsModel.load();
  final secureStore = SecureStore();
  final auth = AuthModel(secureStore);
  await auth.restore();

  final catalogueClient = ApiClient(
    http.Client(),
    host: Env.catalogueHost,
    secureStore: secureStore,
    apiToken: Env.catalogueApiToken,
  );
  final collectionClient = ApiClient(
    http.Client(),
    host: Env.collectionHost,
    secureStore: secureStore,
    sendAuth: false,
  );

  final catalogueRepository = Env.useFakes
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(catalogueClient);
  final tripRepository = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(collectionClient, path: Env.collectionPath);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(
            create: (_) => CatalogueModel(catalogueRepository)),
        ChangeNotifierProvider(create: (_) => TripsModel(tripRepository)),
      ],
      child: const TravelPlannerApp(),
    ),
  );
}

class TravelPlannerApp extends StatelessWidget {
  const TravelPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    return MaterialApp(
      title: 'Travel Planner',
      debugShowCheckedModeBanner: false,
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
          useMaterial3: true),
      home: auth.signedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _titles = ['Explore', 'My trips', 'Settings', 'About'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CatalogueModel>().load();
      context.read<TripsModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CatalogueScreen(),
      const TripsScreen(),
      const SettingsScreen(),
      const AboutScreen(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage), label: 'My trips'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
          NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
        ],
      ),
    );
  }
}
