class CampusRoom {
  CampusRoom({
    required this.id,
    required this.number,
    required this.name,
    this.purpose = '',
    this.department = '',
    this.inCharge = '',
    this.contact = '',
    this.hours = '',
    this.verified = false,
  });

  String id;
  String number;
  String name;
  String purpose;
  String department;
  String inCharge;
  String contact;
  String hours;
  bool verified;

  factory CampusRoom.fromJson(Map<String, dynamic> json) => CampusRoom(
    id: json['id']?.toString() ?? '',
    number: json['number']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    purpose: json['purpose']?.toString() ?? '',
    department: json['department']?.toString() ?? '',
    inCharge: json['inCharge']?.toString() ?? '',
    contact: json['contact']?.toString() ?? '',
    hours: json['hours']?.toString() ?? '',
    verified: json['verified'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'number': number, 'name': name, 'purpose': purpose,
    'department': department, 'inCharge': inCharge, 'contact': contact,
    'hours': hours, 'verified': verified,
  };
}
