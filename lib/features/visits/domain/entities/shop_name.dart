import 'package:equatable/equatable.dart';

class ShopName extends Equatable {
  const ShopName(this.value);

  final String value;

  static const int minLength = 2;
  static const int maxLength = 80;

  static ShopName? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.length < minLength || trimmed.length > maxLength) {
      return null;
    }
    return ShopName(trimmed);
  }

  @override
  List<Object?> get props => [value];
}
