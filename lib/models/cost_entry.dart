class CostEntry {
  String id;
  String stHours;
  String otHours;
  String dtHours;
  String craftSkill;
  String headCount;
  String employeeName;

  CostEntry({
    required this.id,
    this.stHours = '',
    this.otHours = '',
    this.dtHours = '',
    this.craftSkill = '',
    this.headCount = '',
    this.employeeName = '',
  });

  CostEntry copyWith({
    String? id,
    String? stHours,
    String? otHours,
    String? dtHours,
    String? craftSkill,
    String? headCount,
    String? employeeName,
  }) {
    return CostEntry(
      id: id ?? this.id,
      stHours: stHours ?? this.stHours,
      otHours: otHours ?? this.otHours,
      dtHours: dtHours ?? this.dtHours,
      craftSkill: craftSkill ?? this.craftSkill,
      headCount: headCount ?? this.headCount,
      employeeName: employeeName ?? this.employeeName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stHours': stHours,
      'otHours': otHours,
      'dtHours': dtHours,
      'craftSkill': craftSkill,
      'headCount': headCount,
      'employeeName': employeeName,
    };
  }

  factory CostEntry.fromJson(Map<String, dynamic> json) {
    return CostEntry(
      id: json['id'] ?? '',
      stHours: json['stHours'] ?? '',
      otHours: json['otHours'] ?? '',
      dtHours: json['dtHours'] ?? '',
      craftSkill: json['craftSkill'] ?? '',
      headCount: json['headCount'] ?? '',
      employeeName: json['employeeName'] ?? '',
    );
  }
}
