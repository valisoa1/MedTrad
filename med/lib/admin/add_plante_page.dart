import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:med/admin/admin_login.dart';
import 'dart:convert';

import 'package:med/admin/plante_list_page.dart';

class AddPlantePage extends StatefulWidget {
  const AddPlantePage({Key? key}) : super(key: key);

  @override
  State<AddPlantePage> createState() => _AddPlantePageState();
}

class _AddPlantePageState extends State<AddPlantePage> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController usageController = TextEditingController();
  final TextEditingController traitementController = TextEditingController();

  Future<void> addPlante() async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:3000/addPlante'), // adresse backend
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nom': nomController.text,
        'usage': usageController.text,
        'traitement': traitementController.text,
      }),
    );

    final data = jsonDecode(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(data['message'])),
    );

    if (response.statusCode == 200) {
      nomController.clear();
      usageController.clear();
      traitementController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
        title: const Text("Ajouter une Plante"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const AdminLoginPage()),
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            tooltip: 'Voir la liste des plantes',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PlanteListPage()),
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: nomController, decoration: InputDecoration(labelText: "Nom de la plante")),
            TextField(controller: usageController, decoration: InputDecoration(labelText: "Usage")),
            TextField(controller: traitementController, decoration: InputDecoration(labelText: "Traitement")),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: addPlante,
              child: Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }
}
