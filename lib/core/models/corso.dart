class Corso {
  final int id;
  final String nome;
  final String descrizione;
  final int idSede;
  final int idTutor;

  Corso({
    required this.id,
    required this.nome,
    required this.descrizione,
    required this.idSede,
    required this.idTutor,
  });

  factory Corso.fromJson(Map<String, dynamic> json) {
    return Corso(
      id: json['id'],
      nome: json['nome'],
      descrizione: json['descrizione'],
      idSede: json['idSede'],
      idTutor: json['idTutor'],
    );
  }
}

class AggiungiCorsoRequestDTO {
  final String nome;
  final String descrizione;
  final int idSede;
  final int idTutor;

  AggiungiCorsoRequestDTO({
    required this.nome,
    required this.descrizione,
    required this.idSede,
    required this.idTutor,
  });

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'descrizione': descrizione,
      'idSede': idSede,
      'idTutor': idTutor,
    };
  }
}

class ModificaCorsoRequestDTO {
  final int id;
  final String nome;
  final String descrizione;
  final int idSede;
  final int idTutor;

  ModificaCorsoRequestDTO({
    required this.id,
    required this.nome,
    required this.descrizione,
    required this.idSede,
    required this.idTutor,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descrizione': descrizione,
      'idSede': idSede,
      'idTutor': idTutor,
    };
  }
}
