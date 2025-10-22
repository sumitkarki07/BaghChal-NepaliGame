import 'package:flutter/material.dart';
import '../services/room_sync_stub.dart';
import '../services/room_sync_firebase.dart';
import 'game_page.dart';

class OnlineMenu extends StatefulWidget {
  const OnlineMenu({super.key});

  @override
  State<OnlineMenu> createState() => _OnlineMenuState();
}

class _OnlineMenuState extends State<OnlineMenu> {
  final TextEditingController _codeCtrl = TextEditingController();

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Online Play')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FilledButton(
              onPressed: () async {
                String code;
                try {
                  code = await RoomSyncFirebase.createRoom();
                } catch (_) {
                  code = RoomSyncStub.createRoom();
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GamePage.online(code: code),
                  ),
                );
              },
              child: const Text('Create Room'),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 5,
                    decoration: const InputDecoration(
                      labelText: 'Enter 5-digit code',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: () async {
                    final code = _codeCtrl.text.trim();
                    if (code.length != 5) return;

                    // Try Firebase first then fallback to stub
                    bool exists = false;
                    try {
                      final firebase = RoomSyncFirebase.forCode(code);
                      exists = await firebase.exists();
                    } catch (_) {}

                    if (!exists) {
                      final room = RoomSyncStub.join(code);
                      if (room == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Room not found')),
                        );
                        return;
                      }
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GamePage.online(code: code),
                      ),
                    );
                  },
                  child: const Text('Join'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'This currently uses local stub sync.\nNext step: Firebase realtime sync.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
