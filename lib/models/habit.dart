class Habit {
  final int? id;
  final String name;
  final String description;
  final String color;
  final String icon;
  final int sortOrder;
  final int isActive;
  final String createdAt;

  Habit({
    this.id,
    this.name = '',
    this.description = '',
    this.color = '#4CAF50',
    this.icon = 'check',
    this.sortOrder = 0,
    this.isActive = 1,
    this.createdAt = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'color': color,
        'icon': icon,
        'sort_order': sortOrder,
        'is_active': isActive,
        'created_at': createdAt,
      };

  factory Habit.fromMap(Map<String, dynamic> map) => Habit(
        id: map['id'] as int?,
        name: map['name'] as String? ?? '',
        description: map['description'] as String? ?? '',
        color: map['color'] as String? ?? '#4CAF50',
        icon: map['icon'] as String? ?? 'check',
        sortOrder: map['sort_order'] as int? ?? 0,
        isActive: map['is_active'] as int? ?? 1,
        createdAt: map['created_at'] as String? ?? '',
      );

  Habit copyWith({
    int? id,
    String? name,
    String? description,
    String? color,
    String? icon,
    int? sortOrder,
    int? isActive,
    String? createdAt,
  }) =>
      Habit(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        color: color ?? this.color,
        icon: icon ?? this.icon,
        sortOrder: sortOrder ?? this.sortOrder,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );
}
