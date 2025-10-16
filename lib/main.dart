import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mascotas_perdidas/presentation/pages/splash_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  // Asegura que los widgets de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();
  
  // Carga las variables de entorno del archivo .env
  await dotenv.load(fileName: ".env");

  // Inicializa Supabase con tu URL y tu clave anónima
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MyApp());
}

// Creamos una instancia global del cliente de Supabase para un fácil acceso en toda la app
final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Oculta la cinta de "Debug" en la esquina
      debugShowCheckedModeBanner: false,
      title: 'Mascotas Perdidas',
      // Define un tema oscuro base para la aplicación
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.deepPurple,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: Colors.deepPurple),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.deepPurple,
          ),
        ),
      ),
      // La página de inicio es SplashPage, que decidirá a dónde redirigir al usuario
      home: const SplashPage(),
    );
  }
}