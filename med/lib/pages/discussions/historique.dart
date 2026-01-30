import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoriquePage extends StatefulWidget {
  const HistoriquePage({Key? key}) : super(key: key);

  @override
  State<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends State<HistoriquePage> {
  List<Map<String, dynamic>> historiques = [];

  @override
  void initState() {
    super.initState();
    _loadHistorique();
  }

  Future<void> _loadHistorique() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('all_chats');
    if (data != null) {
      setState(() {
        historiques = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  Future<void> _saveHistorique() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('all_chats', jsonEncode(historiques));
  }

  Future<void> _deleteChat(int index) async {
    setState(() {
      historiques.removeAt(index);
    });
    _saveHistorique();
  }

  void _openChat(Map<String, dynamic> chat) {
    Navigator.pop(context, List<Map<String, String>>.from(chat['messages']));
  }

  void _newChat() async {
    Navigator.pop(context, 'newChat');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("💬 Historique des conversations"),
        backgroundColor: Colors.green.shade700,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: _newChat,
              icon: const Icon(Icons.add),
              label: const Text("Nouveau chat"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(
            child: historiques.isEmpty
                ? const Center(
                    child: Text(
                      "Aucun historique pour le moment 🌱",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: historiques.length,
                    itemBuilder: (context, index) {
                      final chat = historiques[index];
                      return Card(
                        margin:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 2,
                        child: ListTile(
                          onTap: () => _openChat(chat),
                          leading: const Icon(Icons.chat_bubble_outline,
                              color: Colors.green),
                          title: Text(
                            chat['title'] ?? 'Conversation sans titre',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Messages : ${chat['messages'].length}",
                            style: const TextStyle(color: Colors.grey),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteChat(index),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
