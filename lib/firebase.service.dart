import 'package:cloud_firestore/cloud_firestore.dart';

FirebaseFirestore db = FirebaseFirestore.instance; //Istancia de la BD

Future<List> getIncidents() async {
  List incidents = [];
  //Colección en Firebase 'cybersecurity'
  CollectionReference collectincidents = db.collection('cybersecurity');

  //Recupero los valores de la colección
  QuerySnapshot queryIncidents = await collectincidents.get();

  //Recorro la lista de documentos de la colección
  for (final documento in queryIncidents.docs) {
    incidents.add(documento.data());
  }

  return incidents;
}

Future<void> addincidents(String descripcion) async {
  await db.collection('cybersecurity').add({"descripcion": descripcion});
}
