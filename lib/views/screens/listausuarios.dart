import 'package:flutter/material.dart';
import 'actualizar.dart';
import '../../data/operaciones.dart';
import '../../models/note.dart';

class Listausuarios extends StatefulWidget {
  const Listausuarios({super.key});

  @override
  State<Listausuarios> createState() => _ListausuariosState();
}

class _ListausuariosState extends State<Listausuarios> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Milista());
  }
}

class Milista extends StatefulWidget {
  const Milista({super.key});

  @override
  State<Milista> createState() => MilistaState();
}

class MilistaState extends State<Milista> {
  List<Note> muestraUsuarios = [];

  @override
  void initState() {
    super.initState();
    _obtenerDatosBD(); // <-- faltaba el punto y coma
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: muestraUsuarios.length,
      itemBuilder: (context, index) => _cargarElementos(index),
    ); // <-- faltaba cerrar con paréntesis y punto y coma
  }

  Future<void> _obtenerDatosBD() async {
    List<Note> auxmuestraUsuarios = await Operaciones.consulta();
    setState(() {
      muestraUsuarios = auxmuestraUsuarios;
    });
  }

  Widget _cargarElementos(int index) {
    return Dismissible(
      key: Key(index.toString()),
      direction: DismissDirection.startToEnd,
      background: Container(
        color: Colors.blue,
        child: Row(children: [Icon(Icons.delete), Text("borrar")]),
      ),
      onDismissed: (direction) {
        Operaciones.eliminar(muestraUsuarios[index]);
      },
      child: ListTile(
        title: Text(muestraUsuarios[index].usuario),
        trailing: MaterialButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Actualizar(note: muestraUsuarios[index]),
              ),
            );
          },
          child: Icon(Icons.edit),
        ),
      ),
    );
  }
}
