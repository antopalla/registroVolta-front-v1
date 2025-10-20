class Studente {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String? codiceFiscale;
  final String username;
  final String ruolo;
  final int? idCorso;
  final int? idDiario; // NUOVO CAMPO

  Studente({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    this.codiceFiscale,
    required this.username,
    required this.ruolo,
    this.idCorso,
    this.idDiario, // NUOVO CAMPO
  });

  factory Studente.fromJson(Map<String, dynamic> json) {
    return Studente(
      id: json['id'],
      nome: json['nome'] ?? 'Nome non disp.',
      cognome: json['cognome'] ?? 'Cognome non disp.',
      dataNascita: json['dataNascita'],
      codiceFiscale: json['codiceFiscale'],
      username: json['username'] ?? 'Username non disp.',
      ruolo: json['ruolo'] ?? 'Ruolo non disp.',
      idCorso: json['idCorso'],
      idDiario: json['idDiario'], // NUOVO CAMPO
    );
  }
}

// DTO per la modifica - ORA COMPLETO
class ModificaStudenteRequestDTO {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita; // NUOVO CAMPO
  final String codiceFiscale;
  final int? idCorso;
  final int? idDiario; // NUOVO CAMPO

  ModificaStudenteRequestDTO({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita, // NUOVO CAMPO
    required this.codiceFiscale,
    this.idCorso,
    this.idDiario, // NUOVO CAMPO
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'cognome': cognome,
      'dataNascita': dataNascita, // NUOVO CAMPO
      'codiceFiscale': codiceFiscale,
      'idCorso': idCorso,
      'idDiario': idDiario, // NUOVO CAMPO
    };
  }
}

// DTO per l'aggiunta - ORA COMPLETO
class AggiungiStudenteRequestDTO {
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String codiceFiscale;
  final int? idCorso;
  final int? idDiario; // NUOVO CAMPO

  AggiungiStudenteRequestDTO({
    required this.nome,
    required this.cognome,
    this.dataNascita,
    required this.codiceFiscale,
    this.idCorso,
    this.idDiario, // NUOVO CAMPO
  });

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'cognome': cognome,
      'dataNascita': dataNascita,
      'codiceFiscale': codiceFiscale,
      'idCorso': idCorso,
      'idDiario': idDiario, // NUOVO CAMPO
    };
  }
}

class UsernamePasswordResponseDTO {
  final String username;
  final String plainPassword; // MODIFICA: Il nome ora corrisponde all'API

  UsernamePasswordResponseDTO({
    required this.username,
    required this.plainPassword, // MODIFICA
  });

  factory UsernamePasswordResponseDTO.fromJson(Map<String, dynamic> json) {
    return UsernamePasswordResponseDTO(
      username: json['username'] ?? 'N/A',
      plainPassword: json['plainPassword'] ?? 'N/A', // MODIFICA: Leggiamo il campo corretto
    );
  }
}
