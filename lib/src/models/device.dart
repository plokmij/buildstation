class Device {
  final String id;
  final String model;
  final String status;

  Device({
    required this.id,
    required this.model,
    required this.status,
  });

  bool get isOnline => status == 'device';

  @override
  String toString() => '$id ($model) [$status]';
}
