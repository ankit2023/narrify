import 'package:equatable/equatable.dart';

class CustomVoice extends Equatable {
  final String id;
  final String name;
  final double pitch;
  final double rate;
  final String? locale;
  final String? voiceName;

  const CustomVoice({
    required this.id,
    required this.name,
    required this.pitch,
    required this.rate,
    this.locale,
    this.voiceName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'pitch': pitch,
      'rate': rate,
      'locale': locale,
      'voiceName': voiceName,
    };
  }

  factory CustomVoice.fromJson(Map<String, dynamic> json) {
    return CustomVoice(
      id: json['id'],
      name: json['name'],
      pitch: json['pitch'],
      rate: json['rate'],
      locale: json['locale'],
      voiceName: json['voiceName'],
    );
  }

  @override
  List<Object?> get props => [id, name, pitch, rate, locale, voiceName];
}
