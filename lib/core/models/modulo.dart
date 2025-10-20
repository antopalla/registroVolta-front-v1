// Rappresenta un Modulo come viene ricevuto dal backend.
class Modulo {
  final int id;
  final String denominazione;
  final int idCorso;
  final int idDocente;

  Modulo({
    required this.id,
    required this.denominazione,
    required this.idCorso,
    required this.idDocente,
  });

  factory Modulo.fromJson(Map<String, dynamic> json) {
    return Modulo(
      id: json['id'],
      denominazione: json['denominazione'] ?? 'Denominazione non disponibile',
      idCorso: json['idCorso'],
      idDocente: json['idDocente'],
    );
  }
}

/// DTO per la richiesta di aggiunta di un nuovo modulo.
class AggiungiModuloRequestDTO {
  final String denominazione;
  final int idCorso;
  final int idDocente;

  AggiungiModuloRequestDTO({
    required this.denominazione,
    required this.idCorso,
    required this.idDocente,
  });

  Map<String, dynamic> toJson() {
    return {
      'denominazione': denominazione,
      'idCorso': idCorso,
      'idDocente': idDocente,
    };
  }
}

/// DTO per la richiesta di modifica di un modulo esistente.
class ModificaModuloRequestDTO {
  final int id;
  final String denominazione;
  final int idCorso;
  final int idDocente;

  ModificaModuloRequestDTO({
    required this.id,
    required this.denominazione,
    required this.idCorso,
    required this.idDocente,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'denominazione': denominazione,
      'idCorso': idCorso,
      'idDocente': idDocente,
    };
  }
}
