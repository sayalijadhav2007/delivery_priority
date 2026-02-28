import 'package:dual_role_delivery_app/domain/models/location.dart';

class MumbaiArea {
  final String label;
  final Location location;

  const MumbaiArea(this.label, this.location);
}

const mumbaiAreas = [
  MumbaiArea('Borivali', Location(19.2307, 72.8567)),
  MumbaiArea('Kandivali', Location(19.2048, 72.8517)),
  MumbaiArea('Malad', Location(19.1860, 72.8485)),
];
