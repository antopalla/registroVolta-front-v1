// Questo modello rappresenta un Tutor come ricevuto dal backend
class Tutor {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String? codiceFiscale;
  final String username;

  Tutor({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    this.codiceFiscale,
    required this.username,
  });

  factory Tutor.fromJson(Map<String, dynamic> json) {
    return Tutor(
      id: json['id'],
      nome: json['nome'] ?? 'Nome non disp.',
      cognome: json['cognome'] ?? 'Cognome non disp.',
      dataNascita: json['dataNascita'],
      codiceFiscale: json['codiceFiscale'],
      username: json['username'] ?? 'Username non disp.',
    );
  }
}

// DTO per la richiesta di aggiunta di un nuovo tutor
class AggiungiTutorRequestDTO {
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String codiceFiscale;

  AggiungiTutorRequestDTO({
    required this.nome,
    required this.cognome,
    this.dataNascita,
    required this.codiceFiscale,
  });

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'cognome': cognome,
      'dataNascita': dataNascita,
      'codiceFiscale': codiceFiscale,
    };
  }
}

// DTO per la richiesta di modifica di un tutor esistente
class ModificaTutorRequestDTO {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String codiceFiscale;

  ModificaTutorRequestDTO({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    required this.codiceFiscale,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'cognome': cognome,
      'dataNascita': dataNascita,
      'codiceFiscale': codiceFiscale,
    };
  }
}
