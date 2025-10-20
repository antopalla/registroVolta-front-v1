/// Rappresenta una Assenza come viene ricevuta dal backend.
class Assenza {
  final int id;
  final double durata;
  final int idStudente;
  final int idLezione;

  Assenza({
    required this.id,
    required this.durata,
    required this.idStudente,
    required this.idLezione,
  });

  factory Assenza.fromJson(Map<String, dynamic> json) {
    return Assenza(
      id: json['id'],
      // Assicuriamoci che il double venga letto correttamente
      durata: (json['durata'] as num).toDouble(),
      idStudente: json['idStudente'],
      idLezione: json['idLezione'],
    );
  }
}

/// DTO per la richiesta di aggiunta di una nuova assenza.
class AggiungiAssenzaRequestDTO {
  final double durata;
  final int idStudente;
  final int idLezione;

  AggiungiAssenzaRequestDTO({
    required this.durata,
    required this.idStudente,
    required this.idLezione,
  });

  Map<String, dynamic> toJson() => {
    'durata': durata,
    'idStudente': idStudente,
    'idLezione': idLezione,
  };
}

/// DTO per la richiesta di modifica di un'assenza esistente.
class ModificaAssenzaRequestDTO {
  final int id;
  final double durata;

  ModificaAssenzaRequestDTO({required this.id, required this.durata});

  Map<String, dynamic> toJson() => {'id': id, 'durata': durata};
}
