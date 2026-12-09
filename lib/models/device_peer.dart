class DevicePeer {
  const DevicePeer({
    required this.id,
    required this.name,
    required this.platform,
    required this.address,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String platform;
  final String address;
  final bool isAvailable;
}
