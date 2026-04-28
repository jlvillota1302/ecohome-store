import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../config.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  socket_io.Socket? socket;
  List messages = [];
  final textCtrl = TextEditingController();
  String status = 'Conectando...';

  @override
  void initState() {
    super.initState();
    connectSocket();
  }

  Future<void> connectSocket() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null) {
      setState(() {
        status = 'Token no encontrado. Vuelve a iniciar sesión.';
      });
      return;
    }

    socket = socket_io.io(
      socketUrl,
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    socket!.onConnect((_) {
      setState(() {
        status = 'Conectado';
      });
    });

    socket!.onConnectError((_) {
      setState(() {
        status = 'Error de conexión al socket';
      });
    });

    socket!.onDisconnect((_) {
      setState(() {
        status = 'Desconectado';
      });
    });

    socket!.on('messages', (data) {
      setState(() {
        messages = List.from(data as Iterable);
      });
    });

    socket!.on('new-message', (msg) {
      setState(() {
        messages.add(msg);
      });
    });
  }

  void sendMessage() {
    final text = textCtrl.text.trim();
    if (text.isEmpty) return;

    socket?.emit('new-message', {'text': text});
    textCtrl.clear();
  }

  @override
  void dispose() {
    socket?.disconnect();
    textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat EcoHome')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.grey.shade200,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Text(status),
          ),
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text('Cargando mensajes...'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: messages.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final msg = messages[i] as Map<String, dynamic>;
                      final user = msg['username'] ?? 'Usuario';
                      final text = msg['text'] ?? '';
                      return ListTile(title: Text(user), subtitle: Text(text));
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: textCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje',
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: sendMessage,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
