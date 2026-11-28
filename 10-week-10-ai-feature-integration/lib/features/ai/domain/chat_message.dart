// satu gelembung chat, dipakai UI dan test tanpa perlu Flutter.
class ChatMessage {
  const ChatMessage({required this.fromUser, required this.text});

  final bool fromUser;
  final String text;
}
