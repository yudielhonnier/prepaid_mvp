// ignore_for_file: public_member_api_docs, sort_constructors_first
class Country {
  Country({
    required this.name,
    required this.code3,
  });
  final String name;
  final String code3;

  @override
  bool operator ==(covariant Country other) {
    if (identical(this, other)) return true;

    return other.code3 == code3;
  }

  @override
  int get hashCode => code3.hashCode;
}
