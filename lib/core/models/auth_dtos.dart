class CambiaPasswordRequestDTO {
  final String vecchiaPassword;
  final String nuovaPassword;
  final String nuovaPasswordRipetuta;

  CambiaPasswordRequestDTO({
    required this.vecchiaPassword,
    required this.nuovaPassword,
    required this.nuovaPasswordRipetuta,
  });

  Map<String, dynamic> toJson() {
    return {
      'vecchiaPassword': vecchiaPassword,
      'nuovaPassword': nuovaPassword,
      'nuovaPasswordRipetuta': nuovaPasswordRipetuta,
    };
  }
}