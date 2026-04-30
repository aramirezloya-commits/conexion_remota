import 'package:flutter/material.dart';
import '../models/contacto.dart';
import '../services/contacto_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  //final ContactoDao dao = ContactoDao();
  List<Contacto> contactos = [];

  @override
  void initState() {
    super.initState();
    cargarContactos();
  }

  Future<void> cargarContactos() async {
    final data = await ContactoService.getContactos();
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
              final nombre = nombreController.text.trim();
              final telefono = telefonoController.text.trim();

              if (nombre.isEmpty || telefono.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Todos los campos son obligatorios")),
                );
                return;
              }

              if (telefono.length < 10) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Teléfono inválido")),
                );
                return;
              }

              try {
              if (contacto == null) {
                await ContactoService.insertContacto(
                  Contacto(nombre: nombre, telefono: telefono),
                );
              } else {
                await ContactoService.updateContacto(
                  Contacto(
                    id: contacto.id,
                    nombre: nombre,
                    telefono: telefono,
                  ),
                );
              }

              if (!mounted) return;

              Navigator.pop(context);
              cargarContactos();
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Contacto guardado")),
              );
            
              } catch (e) {

                if (!mounted) return;

                debugPrint("ERROR REAL: $e");

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Error al guardar")),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

        Future<void> eliminarContacto(int id) async {
        bool? confirmar = await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text("Eliminar contacto"),
            content: const Text("¿Estás seguro de eliminar este contacto?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text("Cancelar"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text("Eliminar"),
              ),
            ],
          ),
        );

        if (confirmar == true) {
          try {
            await ContactoService.deleteContacto(id);

            if (!mounted) return;

            cargarContactos();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Contacto eliminado")),
            );

          } catch (e) {

            if (!mounted) return;

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Error al eliminar")),
            );
          }
        }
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