class CampusRoom {
  CampusRoom({
    required this.id,
    required this.number,
    required this.name,
    this.purpose = '',
    this.contact = '',
    this.hours = '',
    this.verified = true,
  });

  String id;
  String number;
  String name;
  String purpose;
  String contact;
  String hours;
  bool verified;

  factory CampusRoom.fromJson(Map<String, dynamic> json) => CampusRoom(
    id: json['id']?.toString() ?? '',
    number: json['number']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    purpose: json['purpose']?.toString() ?? '',
    contact: json['contact']?.toString() ?? '',
    hours: json['hours']?.toString() ?? '',
    verified: json['verified'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'number': number, 'name': name, 'purpose': purpose,
    'contact': contact,
    'hours': hours, 'verified': verified,
  };
}
