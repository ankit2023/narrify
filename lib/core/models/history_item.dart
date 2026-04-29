import 'package:equatable/equatable.dart';

class HistoryItem extends Equatable {
  final String id;
  final String text;
  final String voiceId;
  final String voiceName;
  final String fileName;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.text,
    required this.voiceId,
    required this.voiceName,
    required this.fileName,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'voiceId': voiceId,
      'voiceName': voiceName,
      'fileName': fileName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      id: json['id'],
      text: json['text'],
      voiceId: json['voiceId'],
      voiceName: json['voiceName'],
      fileName: json['fileName'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  @override
  List<Object?> get props => [id, text, voiceId, voiceName, fileName, createdAt];
}
