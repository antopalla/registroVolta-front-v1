class Utente {
  final int id;
  final String nome;
  final String cognome;
  final String? dataNascita;
  final String? codiceFiscale;
  final String username;
  final String ruolo;
  // Il campo 'primoAccesso' è stato rimosso da qui

  Utente({
    required this.id,
    required this.nome,
    required this.cognome,
    this.dataNascita,
    this.codiceFiscale,
    required this.username,
    required this.ruolo,
  });

  factory Utente.fromJson(Map<String, dynamic> json) {
    return Utente(
      id: json['id'],
      nome: json['nome'],
      cognome: json['cognome'],
      dataNascita: json['dataNascita'],
      codiceFiscale: json['codiceFiscale'],
      username: json['username'],
      ruolo: json['ruolo'],
      // 'primoAccesso' non viene più letto da qui
    );
  }
}
