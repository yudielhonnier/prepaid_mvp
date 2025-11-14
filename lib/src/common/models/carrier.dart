// ignore_for_file: public_member_api_docs, sort_constructors_first
class Carrier {
  Carrier({
    required this.name,
  });
  final String name;

  @override
  bool operator ==(covariant Carrier other) {
    if (identical(this, other)) return true;

    return other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
