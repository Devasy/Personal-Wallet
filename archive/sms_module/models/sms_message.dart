class SmsMessage {
  final String id;
  final String sender;
  final String body;
  final DateTime timestamp;
  final String? type; // SMS type if available

  const SmsMessage({
    required this.id,
    required this.sender,
    required this.body,
    required this.timestamp,
    this.type,
  });

  factory SmsMessage.fromJson(Map<String, dynamic> json) {
    return SmsMessage(
      id: json['id'] as String,
      sender: json['sender'] as String,
      body: json['body'] as String,
      timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp'] as int),
      type: json['type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender,
      'body': body,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'type': type,
    };
  }

  @override
  String toString() {
    return 'SmsMessage(id: $id, sender: $sender, timestamp: $timestamp)';
  }
}
