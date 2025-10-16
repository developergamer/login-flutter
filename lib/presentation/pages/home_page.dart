import 'package:flutter/material.dart';
import 'package:mascotas_perdidas/main.dart';
import 'package:mascotas_perdidas/presentation/pages/add_pet_page.dart';
import 'package:mascotas_perdidas/presentation/pages/splash_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _cityFilterController = TextEditingController();
  late Future<List<Map<String, dynamic>>> _petsFuture;

  @override
  void initState() {
    super.initState();
    _petsFuture = _fetchPets();
  }

  /// Obtiene las mascotas de Supabase, aplicando el filtro si existe.
  Future<List<Map<String, dynamic>>> _fetchPets() {
    // 1. Inicia la consulta
    var query = supabase.from('pets_lost').select();

    // 2. Aplica el filtro (si es necesario)
    if (_cityFilterController.text.isNotEmpty) {
      query = query.ilike('city', '%${_cityFilterController.text.trim()}%');
    }

    // 3. Ordena los resultados AL FINAL
    return query.order('created_at', ascending: false);
  }

  @override
  void dispose() {
    _cityFilterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mascotas Perdidas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await supabase.auth.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SplashPage()),
                  (route) => false,
                );
              }
            },
          )
        ],
      ),
      body: Column(
        children: [
          // ---- CAMPO DE FILTRO ----
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _cityFilterController,
              decoration: InputDecoration(
                labelText: 'Filtrar por ciudad...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    setState(() {
                      _petsFuture = _fetchPets();
                    });
                  },
                ),
              ),
              onSubmitted: (_) { // Para que funcione al presionar Enter en el teclado
                 setState(() {
                      _petsFuture = _fetchPets();
                    });
              },
            ),
          ),
          // ---- LISTA DE MASCOTAS ----
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _petsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No se encontraron mascotas.'));
                }

                final pets = snapshot.data!;
                return ListView.builder(
                  itemCount: pets.length,
                  itemBuilder: (context, index) {
                    final pet = pets[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8.0),
                              child: Image.network(
                                pet['image_url'],
                                width: double.infinity,
                                height: 200,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  return progress == null ? child : const Center(child: CircularProgressIndicator());
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(pet['description'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('Ubicación: ${pet['location']} - ${pet['city']}'),
                            Text('Contacto: ${pet['contact']}'),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddPetPage()),
          );
          setState(() {
            _petsFuture = _fetchPets();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}