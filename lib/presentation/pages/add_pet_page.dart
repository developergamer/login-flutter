import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mascotas_perdidas/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddPetPage extends StatefulWidget {
  const AddPetPage({super.key});

  @override
  State<AddPetPage> createState() => _AddPetPageState();
}

class _AddPetPageState extends State<AddPetPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controladores para los campos del formulario
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();
  final _cityController = TextEditingController();

  File? _image;
  final _picker = ImagePicker();

  @override
  void dispose() {
    // Es importante limpiar los controladores para liberar memoria
    _descriptionController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50, // Comprime la imagen para que suba más rápido
      );
      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al seleccionar imagen: $e')));
    }
  }

  Future<void> _upload() async {
    // Valida que el formulario esté completo
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // Valida que se haya seleccionado una imagen
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecciona una imagen.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser!.id;
      // Crea un nombre de archivo único usando la fecha y hora
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.${_image!.path.split('.').last}';
      
      // 1. Subir la imagen a Supabase Storage
      await supabase.storage.from('pets-lost-images').upload(fileName, _image!);

      // 2. Obtener la URL pública de la imagen
      final imageUrl = supabase.storage.from('pets-lost-images').getPublicUrl(fileName);

      // 3. Insertar el registro en la tabla 'pets_lost'
      await supabase.from('pets_lost').insert({
        'user_id': userId,
        'image_url': imageUrl,
        'description': _descriptionController.text.trim(),
        'location': _locationController.text.trim(),
        'contact': _contactController.text.trim(),
        'city': _cityController.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Anuncio publicado con éxito!')),
        );
        Navigator.of(context).pop(); // Regresa a la página anterior
      }
    } on StorageException catch (error) {
       if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error de almacenamiento: ${error.message}')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error inesperado: $error')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar Mascota Perdida')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Contenedor para la imagen
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _image != null
                    ? ClipRRect( // Para que la imagen respete los bordes redondeados
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(_image!, fit: BoxFit.cover),
                      )
                    : const Center(child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 50),
                          SizedBox(height: 8),
                          Text('Toca para seleccionar una foto'),
                        ],
                      )),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Descripción detallada'),
              validator: (value) => value!.isEmpty ? 'Este campo es obligatorio' : null,
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(labelText: 'Ubicación (Ej: Parque Central)'),
              validator: (value) => value!.isEmpty ? 'Este campo es obligatorio' : null,
            ),
             const SizedBox(height: 16),
            TextFormField(
              controller: _cityController,
              decoration: const InputDecoration(labelText: 'Ciudad'),
              validator: (value) => value!.isEmpty ? 'Este campo es obligatorio' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _contactController,
              decoration: const InputDecoration(labelText: 'Información de contacto (Teléfono o Email)'),
              validator: (value) => value!.isEmpty ? 'Este campo es obligatorio' : null,
            ),
            const SizedBox(height: 24),
            // Muestra un indicador de carga o el botón
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _upload,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Publicar Anuncio'),
                  ),
          ],
        ),
      ),
    );
  }
}