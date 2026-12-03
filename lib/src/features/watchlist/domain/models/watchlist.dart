class Watchlist {
  final String name;
  final List<String> symbols;

  const Watchlist({required this.name, required this.symbols});

  Watchlist copyWith({String? name, List<String>? symbols}) {
    return Watchlist(
      name: name ?? this.name,
      symbols: symbols ?? List.of(this.symbols),
    );
  }

  Map<String, dynamic> toMap() => {'name': name, 'symbols': symbols};

  factory Watchlist.fromMap(Map<dynamic, dynamic> map) {
    return Watchlist(
      name: map['name'] as String,
      symbols: (map['symbols'] as List).cast<String>(),
    );
  }
}
