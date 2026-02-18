enum AlertType { power, water }
enum AlertStatus { ongoing, resolved }

class Alert {
  final String id;
  final AlertType type;
  final String title;
  final String time;
  final String provider;
  final AlertStatus status;
  final String location;
 final String description;

  Alert({
    required this.id,
    required this.type,
    required this.title,
    required this.time,
    required this.provider,
    required this.status,
    required this.location,
    required this.description,
  });

  String get typeString => type == AlertType.power ? 'Power' : 'Water';
  String get statusString => status == AlertStatus.ongoing ? 'Ongoing' : 'Resolved';
}