import 'package:supabase_flutter/supabase_flutter.dart';

class ShopMessage {
  ShopMessage.fromRow(Map<String, dynamic> row)
    : body = row['body'] as String,
      fromAdmin = row['from_admin'] as bool,
      sentAt = DateTime.parse(row['created_at'] as String).toLocal();

  final String body;
  final bool fromAdmin;
  final DateTime sentAt;
}

class CustomerConversation {
  CustomerConversation.fromRow(Map<String, dynamic> row)
    : customerId = row['customer_id'] as String,
      customerEmail = row['customer_email'] as String;

  final String customerId;
  final String customerEmail;

  String get label => customerEmail.isEmpty ? customerId : customerEmail;
}

class MessagingBackend {
  const MessagingBackend(this.client);

  final SupabaseClient client;

  Future<bool> isAdmin() async => await client.rpc<bool>('is_mmr_admin');

  Stream<List<CustomerConversation>> conversations() => client
      .from('mmr_conversations')
      .stream(primaryKey: ['customer_id'])
      .order('last_message_at', ascending: false)
      .map((rows) => rows.map(CustomerConversation.fromRow).toList());

  Stream<List<ShopMessage>> messages(String customerId) => client
      .from('mmr_messages')
      .stream(primaryKey: ['id'])
      .eq('customer_id', customerId)
      .order('id', ascending: false)
      .limit(100)
      .map((rows) => rows.map(ShopMessage.fromRow).toList());

  Future<void> send(String customerId, String text, String requestId) async {
    await client.rpc<void>(
      'send_mmr_message',
      params: {
        'thread_customer': customerId,
        'message_body': text,
        'message_request_id': requestId,
      },
    );
  }
}
