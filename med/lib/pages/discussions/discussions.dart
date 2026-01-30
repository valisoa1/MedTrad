// import 'package:flutter/material.dart';
// import 'package:med/services/bot_service.dart';

// class DiscussionPage extends StatefulWidget {
//   const DiscussionPage({Key? key}) : super(key: key);

//   @override
//   State<DiscussionPage> createState() => _ChatPageState();
// }

// class _ChatPageState extends State<DiscussionPage> {
//   final TextEditingController _controller = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final List<Map<String, String>> chatMessages = [];
//   final String sessionId = 'user123';

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Chat Médecine Traditionnelle'),
//         centerTitle: true,
//         backgroundColor: Colors.green.shade700,
//       ),
//       body: Column(
//         children: [
//           // Zone des messages
//           Expanded(
//             child: ListView.builder(
//               controller: _scrollController,
//               padding: const EdgeInsets.all(10),
//               itemCount: chatMessages.length,
//               itemBuilder: (context, index) {
//                 final message = chatMessages[index];
//                 final isUser = message['sender'] == 'user';
//                 return Align(
//                   alignment:
//                       isUser ? Alignment.centerRight : Alignment.centerLeft,
//                   child: Container(
//                     margin: const EdgeInsets.symmetric(vertical: 5),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: isUser
//                           ? Colors.green.shade600
//                           : Colors.grey.shade300,
//                       borderRadius: BorderRadius.only(
//                         topLeft: const Radius.circular(16),
//                         topRight: const Radius.circular(16),
//                         bottomLeft: Radius.circular(isUser ? 16 : 0),
//                         bottomRight: Radius.circular(isUser ? 0 : 16),
//                       ),
//                     ),
//                     child: Text(
//                       message['text']!,
//                       style: TextStyle(
//                         color: isUser ? Colors.white : Colors.black,
//                         fontSize: 16,
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           // Zone de saisie
//           Padding(
//             padding: const EdgeInsets.all(8),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _controller,
//                     decoration: InputDecoration(
//                       hintText: 'Écrivez un message...',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 10),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 CircleAvatar(
//                   backgroundColor: Colors.green.shade700,
//                   child: IconButton(
//                     icon: const Icon(Icons.send, color: Colors.white),
//                     onPressed: _sendMessage,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _sendMessage() async {
//     final message = _controller.text.trim();
//     if (message.isEmpty) return;

//     setState(() {
//       chatMessages.add({'sender': 'user', 'text': message});
//     });
//     _controller.clear();
//     _scrollToBottom();

//     final reply = await sendMessageToBot(message, sessionId);

//     setState(() {
//       chatMessages.add({'sender': 'bot', 'text': reply});
//     });
//     _scrollToBottom();
//   }

//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _scrollController.animateTo(
//         _scrollController.position.maxScrollExtent,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     });
//   }
// }





import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:med/services/bot_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'historique.dart'; // 🔁 à créer juste après

class DiscussionPage extends StatefulWidget {
  const DiscussionPage({Key? key}) : super(key: key);

  @override
  State<DiscussionPage> createState() => _DiscussionPageState();
}

class _DiscussionPageState extends State<DiscussionPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> chatMessages = [];
  final String sessionId = 'user123';

  @override
  void initState() {
    super.initState();
    _loadSavedChat(); // 🔹 Charge l'historique si existant
  }

  Future<void> _loadSavedChat() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('last_chat');
    if (saved != null) {
      setState(() {
        chatMessages.addAll(List<Map<String, String>>.from(jsonDecode(saved)));
      });
    }
  }

  Future<void> _saveChat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_chat', jsonEncode(chatMessages));
  }

  Future<void> _saveToHistorique() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('all_chats');
  List<Map<String, dynamic>> allChats =
      data != null ? List<Map<String, dynamic>>.from(jsonDecode(data)) : [];

  if (chatMessages.isEmpty) return;

  // Détermine un titre automatique (par ex. le premier message)
  final title = chatMessages.first['text']!.length > 20
      ? chatMessages.first['text']!.substring(0, 20) + '...'
      : chatMessages.first['text'];

  allChats.add({
    'title': title,
    'messages': chatMessages,
    'timestamp': DateTime.now().toIso8601String(),
  });

  await prefs.setString('all_chats', jsonEncode(allChats));
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Médecine Traditionnelle'),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "Voir l'historique",
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoriquePage(),
                ),
              );

              if (result == 'newChat') {
                setState(() {
                  chatMessages.clear();
                });
                _saveChat();
              } else if (result is List<Map<String, String>>) {
                setState(() {
                  chatMessages
                    ..clear()
                    ..addAll(result);
                });
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: chatMessages.length,
              itemBuilder: (context, index) {
                final message = chatMessages[index];
                final isUser = message['sender'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green.shade600 : Colors.grey.shade300,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isUser ? 16 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 16),
                      ),
                    ),
                    child: Text(
                      message['text'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Écrivez un message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.green.shade700,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _sendMessage() async {
    final message = _controller.text.trim();
    if (message.isEmpty) return;

    setState(() {
      chatMessages.add({'sender': 'user', 'text': message});
    });
    _controller.clear();
    _scrollToBottom();
    _saveChat();

    final reply = await sendMessageToBot(message, sessionId);

    setState(() {
      chatMessages.add({'sender': 'bot', 'text': reply});
    });
    _scrollToBottom();
    _saveChat();
     _saveToHistorique();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }
}
