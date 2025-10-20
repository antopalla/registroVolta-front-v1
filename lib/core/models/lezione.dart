/// Rappresenta una Lezione come viene ricevuta dal backend.
class Lezione {
  final int id;
  final String data;
  final String oraInizio;
  final String oraFine;
  final String descrizione;
  final int idCorso;
  final int idDocente;
  final int idModulo;

  Lezione({
    required this.id,
    required this.data,
    required this.oraInizio,
    required this.oraFine,
    required this.descrizione,
    required this.idCorso,
    required this.idDocente,
    required this.idModulo,
  });

  factory Lezione.fromJson(Map<String, dynamic> json) {
    return Lezione(
      id: json['id'],
      data: json['data'] ?? 'N/A',
      oraInizio: json['oraInizio'] ?? 'N/A',
      oraFine: json['oraFine'] ?? 'N/A',
      descrizione: json['descrizione'] ?? 'N/A',
      idCorso: json['idCorso'],
      idDocente: json['idDocente'],
      idModulo: json['idModulo'],
    );
  }
}

/// DTO per la richiesta di aggiunta di una nuova lezione.
class AggiungiLezioneRequestDTO {
  final String data;
  final String oraInizio;
  final String oraFine;
  final String descrizione;
  final int idCorso;
  final int idDocente;
  final int idModulo;

  AggiungiLezioneRequestDTO({
    required this.data,
    required this.oraInizio,
    required this.oraFine,
    required this.descrizione,
    required this.idCorso,
    required this.idDocente,
    required this.idModulo,
  });

  Map<String, dynamic> toJson() => {
        'data': data,
        'oraInizio': oraInizio,
        'oraFine': oraFine,
        'descrizione': descrizione,
        'idCorso': idCorso,
        'idDocente': idDocente,
        'idModulo': idModulo,
      };
}

/// DTO per la richiesta di modifica di una lezione esistente.
class ModificaLezioneRequestDTO {
  final int id;
  final String data;
  final String oraInizio;
  final String oraFine;
  final String descrizione;
  final int idCorso;
  final int idDocente;
  final int idModulo;
  
  ModificaLezioneRequestDTO({
    required this.id,
    required this.data,
    required this.oraInizio,
    required this.oraFine,
    required this.descrizione,
    required this.idCorso,
    required this.idDocente,
    required this.idModulo,
  });

   Map<String, dynamic> toJson() => {
        'id': id,
        'data': data,
        'oraInizio': oraInizio,
        'oraFine': oraFine,
        'descrizione': descrizione,
        'idCorso': idCorso,
        'idDocente': idDocente,
        'idModulo': idModulo,
      };
}
