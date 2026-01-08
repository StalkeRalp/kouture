class Measurements {
  final double? tourPoitrine; // Chest
  final double? tourTaille; // Waist
  final double? tourHanches; // Hips
  final double? longueurBras; // Arm length
  final double? largeurEpaules; // Shoulder width
  final double? longueurJambe; // Leg length
  final double? tourCou; // Neck
  final double? hauteur; // Height
  final String? notes;

  Measurements({
    this.tourPoitrine,
    this.tourTaille,
    this.tourHanches,
    this.longueurBras,
    this.largeurEpaules,
    this.longueurJambe,
    this.tourCou,
    this.hauteur,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'tourPoitrine': tourPoitrine,
      'tourTaille': tourTaille,
      'tourHanches': tourHanches,
      'longueurBras': longueurBras,
      'largeurEpaules': largeurEpaules,
      'longueurJambe': longueurJambe,
      'tourCou': tourCou,
      'hauteur': hauteur,
      'notes': notes,
    };
  }

  factory Measurements.fromJson(Map<String, dynamic> json) {
    return Measurements(
      tourPoitrine: json['tourPoitrine']?.toDouble(),
      tourTaille: json['tourTaille']?.toDouble(),
      tourHanches: json['tourHanches']?.toDouble(),
      longueurBras: json['longueurBras']?.toDouble(),
      largeurEpaules: json['largeurEpaules']?.toDouble(),
      longueurJambe: json['longueurJambe']?.toDouble(),
      tourCou: json['tourCou']?.toDouble(),
      hauteur: json['hauteur']?.toDouble(),
      notes: json['notes'] as String?,
    );
  }

  bool get isEmpty {
    return tourPoitrine == null &&
        tourTaille == null &&
        tourHanches == null &&
        longueurBras == null &&
        largeurEpaules == null &&
        longueurJambe == null &&
        tourCou == null &&
        hauteur == null;
  }
}
