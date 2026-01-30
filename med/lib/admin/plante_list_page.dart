
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PlanteListPage extends StatefulWidget {
  const PlanteListPage({Key? key}) : super(key: key);

  @override
  State<PlanteListPage> createState() => _PlanteListPageState();
}

class _PlanteListPageState extends State<PlanteListPage> {
  List<dynamic> plantes = [];
  bool isLoading = true;

// backend Node.js
  final String baseUrl = 'http://10.0.2.2:3000'; 

  @override
  void initState() {
    super.initState();
    fetchPlantes();
  }

  /// 🔹 Lire toutes les plantes
  Future<void> fetchPlantes() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('$baseUrl/plantes'));
      if (response.statusCode == 200) {
        setState(() {
          plantes = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        throw Exception('Erreur ${response.statusCode}');
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('⚠️ Erreur lors du chargement : $e')),
      );
    }
  }

  /// 🗑 Supprimer une plante
  Future<void> deletePlante(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmation"),
        content: const Text("Voulez-vous vraiment supprimer cette plante ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Supprimer")),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final response = await http.delete(Uri.parse('$baseUrl/plantes/$id'));
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Plante supprimée avec succès')),
          );
          fetchPlantes(); // rafraîchir la liste
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('❌ Erreur lors de la suppression')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('⚠️ Erreur : $e')),
        );
      }
    }
  }

  /// ✏️ Modifier une plante
  Future<void> editPlante(Map plante) async {
    final nomController = TextEditingController(text: plante['nom']);
    final usageController = TextEditingController(text: plante['usage']);
    final traitementController = TextEditingController(text: plante['traitement']);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la plante'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nomController, decoration: const InputDecoration(labelText: 'Nom')),
              TextField(controller: usageController, decoration: const InputDecoration(labelText: 'Usage')),
              TextField(controller: traitementController, decoration: const InputDecoration(labelText: 'Traitement')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final updatedPlante = {
                'nom': nomController.text,
                'usage': usageController.text,
                'traitement': traitementController.text,
              };

              final response = await http.put(
                Uri.parse('$baseUrl/plantes/${plante['id']}'),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode(updatedPlante),
              );

              if (response.statusCode == 200) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Plante mise à jour')),
                );
                fetchPlantes();
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('❌ Erreur de mise à jour')),
                );
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  // ============================
  // 🖼️ Interface principale
  // ============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌿 Liste des Plantes'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context), // 🔙 Retour
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Rafraîchir la liste",
            onPressed: fetchPlantes,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchPlantes,
              child: plantes.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 200),
                      Center(child: Text("Aucune plante trouvée 🌱")),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: plantes.length,
                      itemBuilder: (context, index) {
                        final p = plantes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 3,
                          child: ListTile(
                            leading: const Icon(Icons.local_florist, color: Colors.green),
                            title: Text(p['nom'] ?? 'Nom inconnu', style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              'Usage : ${p['usage'] ?? "Non spécifié"}\n'
                              'Traitement : ${p['traitement'] ?? "Non spécifié"}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  tooltip: "Modifier",
                                  onPressed: () => editPlante(p),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  tooltip: "Supprimer",
                                  onPressed: () => deletePlante(p['id']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
