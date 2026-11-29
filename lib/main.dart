
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/supabase_service.dart';

// MAIN FUNCTION & SUPABASE INITIALIZATION
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SUPABASE CONFIGURATION
  const supabaseUrl =
      String.fromEnvironment('SUPABASE_URL');

  const supabaseKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    throw StateError(
      'Supabase URL or publishable key is missing.',
    );
  }

  // INITIALIZE SUPABASE
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  debugPrint('Supabase initialized successfully!');

  // RUN FLUTTER APPLICATION
  runApp(const MyApp());

  // TEST DATABASE CONNECTION
  try {
    final rowCount =
        await SupabaseService.testConnection();

    debugPrint('Database connection successful!');
    debugPrint('Visible rows: $rowCount');
  } catch (error) {
    debugPrint('Database connection failed: $error');
  }
}

// SUPABASE CLIENT
final supabase = Supabase.instance.client;

// MAIN APPLICATION
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WellMate',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const MyHomePage(
        title: 'WellMate',
      ),
    );
  }
}

// HOME PAGE
class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
  });

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Welcome to WellMate!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            const Text(
              'Flutter & Supabase Integration',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 24),

            const Text(
              'You have pushed the button this many times:',
            ),

            Text(
              '$_counter',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium,
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}
