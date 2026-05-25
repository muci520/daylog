class DietRecord {
  final int? id;
  final String mealType;
  final String foodContent;
  final int calories;
  final String imagePath;
  final String notes;
  final String recordDate;
  final String createdAt;

  DietRecord({
    this.id,
    this.mealType = '',
    this.foodContent = '',
    this.calories = 0,
    this.imagePath = '',
    this.notes = '',
    this.recordDate = '',
    this.createdAt = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'meal_type': mealType,
        'food_content': foodContent,
        'calories': calories,
        'image_path': imagePath,
        'notes': notes,
        'record_date': recordDate,
        'created_at': createdAt,
      };

  factory DietRecord.fromMap(Map<String, dynamic> map) => DietRecord(
        id: map['id'] as int?,
        mealType: map['meal_type'] as String? ?? '',
        foodContent: map['food_content'] as String? ?? '',
        calories: map['calories'] as int? ?? 0,
        imagePath: map['image_path'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
        recordDate: map['record_date'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
      );

  DietRecord copyWith({
    int? id,
    String? mealType,
    String? foodContent,
    int? calories,
    String? imagePath,
    String? notes,
    String? recordDate,
    String? createdAt,
  }) =>
      DietRecord(
        id: id ?? this.id,
        mealType: mealType ?? this.mealType,
        foodContent: foodContent ?? this.foodContent,
        calories: calories ?? this.calories,
        imagePath: imagePath ?? this.imagePath,
        notes: notes ?? this.notes,
        recordDate: recordDate ?? this.recordDate,
        createdAt: createdAt ?? this.createdAt,
      );
}
