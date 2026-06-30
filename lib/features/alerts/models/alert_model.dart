enum AlertType { request, payment, update, system }

class AlertModel {
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final AlertType type;
  final bool isRead;

  const AlertModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
    this.isRead = false,
  });

  AlertModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? timestamp,
    AlertType? type,
    bool? isRead,
  }) {
    return AlertModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
    );
  }
}
