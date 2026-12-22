import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app_dependencies.dart';
import 'firebase_options.dart';
import 'views/home_view.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/search_books_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // O cache automático do Firestore fica desligado: o modo offline usa o
  // cache próprio (BookCacheService), que sinaliza a origem dos dados.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );

  final dependencies = AppDependencies.production();

  // Se já existe sessão salva, abre direto na biblioteca.
  final startRoute = dependencies.authRepository.currentUser == null
      ? '/login'
      : '/home';

  runApp(
    MinhaBibliotecaApp(dependencies: dependencies, startRoute: startRoute),
  );
}

class MinhaBibliotecaApp extends StatelessWidget {
  final AppDependencies dependencies;
  final String startRoute;

  const MinhaBibliotecaApp({
    super.key,
    required this.dependencies,
    this.startRoute = '/login',
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minha Biblioteca',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10121A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      initialRoute: startRoute,
      routes: {
        '/login': (context) => LoginView(dependencies: dependencies),
        '/register': (context) => RegisterView(dependencies: dependencies),
        '/home': (context) => HomeView(dependencies: dependencies),
        '/search': (context) => SearchBooksView(dependencies: dependencies),
      },
    );
  }
}
