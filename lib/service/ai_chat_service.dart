
import 'package:supabase_flutter/supabase_flutter.dart';

class AiChatService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> sendMessage({
    required List<Map<String, String>> messages,
  }) async {
    try {
      final response = await _supabase.functions.invoke(
        'chat-ai',
        body: {
          'messages': messages,
        },
      );

      if (response.status != 200) {
        throw Exception('Gagal menghubungi Chef AI.');
      }

      final result = response.data;

      if (result == null || result['success'] != true) {
        throw Exception(
          result?['error'] ?? 'AI gagal memberikan jawaban.',
        );
      }

      final reply = result['reply'];

      if (reply is! String || reply.trim().isEmpty) {
        throw Exception('Jawaban AI kosong.');
      }

      return reply;
    } on FunctionException catch (e) {
      throw Exception(
        'Gagal menghubungi AI (${e.status}): ${e.details}',
      );
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
