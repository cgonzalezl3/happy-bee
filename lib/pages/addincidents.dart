import 'package:flutter/material.dart';
import 'package:happy_bee/firebase.service.dart';

class Addincidents extends StatelessWidget {
  Addincidents({super.key});
  final TextEditingController descontrol = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          children: [
            Text("Agregar Incidentes"),

            TextField(controller: descontrol),
            ElevatedButton(
              onPressed: () {
                addincidents(descontrol.text).then((_) {});
                Navigator.pop(context);
                // Lógica para agregar el incidente a la base de datos
              },
              child: Text("Guardar"),
            ),
          ],
        ),
      ),
    );
  }
}
