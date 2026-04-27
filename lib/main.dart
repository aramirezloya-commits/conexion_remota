import 'package:flutter/material.dart';
import 'dao/contacto_dao.dart';
import 'models/contacto.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contactos',
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ContactoDao dao = ContactoDao();
  List<Contacto> contactos = [];

  @override
  void initState() {
    super.initState();
    cargarContactos();
  }

  Future<void> cargarContactos() async {
    final data = await dao.getAll();
    setState(() {
      contactos = data;
    });
  }

  void mostrarFormulario({Contacto? contacto}) {
    final nombreController =
        TextEditingController(text: contacto?.nombre ?? '');
    final telefonoController =
        TextEditingController(text: contacto?.telefono ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(contacto == null ? 'Nuevo Contacto' : 'Editar Contacto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            TextField(
              controller: telefonoController,
              decoration: const InputDecoration(labelText: 'Teléfono'),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nombreController.text;
              final telefono = telefonoController.text;

              if (nombre.isEmpty || telefono.isEmpty) return;

              if (contacto == null) {
                // CREATE
                await dao.insert(
                  Contacto(nombre: nombre, telefono: telefono),
                );
              } else {
                // UPDATE
                await dao.update(
                  Contacto(
                    id: contacto.id,
                    nombre: nombre,
                    telefono: telefono,
                  ),
                );
              }

              Navigator.pop(context);
              cargarContactos();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> eliminarContacto(int id) async {
    await dao.delete(id);
    cargarContactos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contactos'),
        centerTitle: true,
      ),
      body: contactos.isEmpty
          ? const Center(child: Text('No hay contactos'))
          : ListView.builder(
              itemCount: contactos.length,
              itemBuilder: (context, index) {
                final c = contactos[index];
                return Card(
                  child: ListTile(
                    title: Text(c.nombre),
                    subtitle: Text(c.telefono),
                    onTap: () => mostrarFormulario(contacto: c),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => eliminarContacto(c.id!),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => mostrarFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }
}