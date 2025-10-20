/// Rappresenta una Sede come viene ricevuta dal backend.
class Sede {
  final int id;
  final String nome;
  final String indirizzo;
  final String citta;
  final String cap;

  Sede({
    required this.id,
    required this.nome,
    required this.indirizzo,
    required this.citta,
    required this.cap,
  });

  factory Sede.fromJson(Map<String, dynamic> json) {
    return Sede(
      id: json['id'],
      nome: json['nome'] ?? 'Nome non disponibile',
      indirizzo: json['indirizzo'] ?? 'Indirizzo non disponibile',
      citta: json['citta'] ?? 'N/D',
      cap: json['cap'] ?? 'N/D',
    );
  }
}

/// DTO per la richiesta di aggiunta di una nuova sede.
class AggiungiSedeRequestDTO {
  final String nome;
  final String indirizzo;
  final String citta;
  final String cap;

  AggiungiSedeRequestDTO({
    required this.nome,
    required this.indirizzo,
    required this.citta,
    required this.cap,
  });

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'indirizzo': indirizzo,
      'citta': citta,
      'cap': cap,
    };
  }
}

/// DTO per la richiesta di modifica di una sede esistente.
class ModificaSedeRequestDTO {
  final int id;
  final String nome;
  final String indirizzo;
  final String citta;
  final String cap;

  ModificaSedeRequestDTO({
    required this.id,
    required this.nome,
    required this.indirizzo,
    required this.citta,
    required this.cap,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'indirizzo': indirizzo,
      'citta': citta,
      'cap': cap,
    };
  }
}