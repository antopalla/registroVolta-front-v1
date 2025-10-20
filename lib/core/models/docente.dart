/// Rappresenta un Docente come ricevuto dal backend.
class Docente {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String? codiceFiscale;
  final String username;

  Docente({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    this.codiceFiscale,
    required this.username,
  });

  factory Docente.fromJson(Map<String, dynamic> json) {
    return Docente(
      id: json['id'],
      nome: json['nome'] ?? 'Nome non disp.',
      cognome: json['cognome'] ?? 'Cognome non disp.',
      dataNascita: json['dataNascita'],
      codiceFiscale: json['codiceFiscale'],
      username: json['username'] ?? 'Username non disp.',
    );
  }
}

/// DTO per la richiesta di aggiunta di un nuovo docente.
class AggiungiDocenteRequestDTO {
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String codiceFiscale;

  AggiungiDocenteRequestDTO({
    required this.nome,
    required this.cognome,
    this.dataNascita,
    required this.codiceFiscale,
  });

  Map<String, dynamic> toJson() => {
        'nome': nome,
        'cognome': cognome,
        'dataNascita': dataNascita,
        'codiceFiscale': codiceFiscale,
      };
}

/// DTO per la richiesta di modifica di un docente esistente.
class ModificaDocenteRequestDTO {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String codiceFiscale;

  ModificaDocenteRequestDTO({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    required this.codiceFiscale,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'cognome': cognome,
        'dataNascita': dataNascita,
        'codiceFiscale': codiceFiscale,
      };
}
