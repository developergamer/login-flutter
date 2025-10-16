import 'package:flutter/material.dart';
import 'package:mascotas_perdidas/main.dart'; // Importa main para acceder a supabase
import 'package:mascotas_perdidas/presentation/pages/home_page.dart';
import 'package:mascotas_perdidas/presentation/pages/login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    // Espera un frame para asegurar que el widget esté montado
    await Future.delayed(Duration.zero);

    final session = supabase.auth.currentSession;

    if (!mounted) return;

    if (session == null) {
      // Si no hay sesión, ve a la página de login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else {
      // Si hay sesión, ve a la página principal
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}