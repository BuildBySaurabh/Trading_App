class Watchlist {
  const Watchlist({
    required this.id,
    required this.name,
    this.symbols = const [],
  });

  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
        id: json['id'] as String,
        name: json['name'] as String,
        symbols: (json['symbols'] as List<dynamic>).cast<String>().toList(),
      );

  final String id;
  final String name;

  /// Display order is list order.
  final List<String> symbols;

  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
        id: id,
        name: name ?? this.name,
        symbols: symbols ?? this.symbols,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'symbols': symbols,
      };
}
