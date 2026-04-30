class Contacto {
  int? id;
  String nombre;
  String telefono;

  Contacto({
    this.id,
    required this.nombre,
    required this.telefono,
  });

  factory Contacto.fromJson(Map<String, dynamic> json) {
    return Contacto(
      id: int.tryParse(json['id'].toString()),
      nombre: json['nombre'],
      telefono: json['telefono'],
    );
  }

  Map<String, dynamic> toJson() {
      return {
        if (id != null) 'id': id.toString(),
        'nombre': nombre,
        'telefono': telefono,
      };
    }
}





