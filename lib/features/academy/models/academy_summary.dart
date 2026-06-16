class AcademySummary {
  const AcademySummary({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.address,
    this.userFullName,
    this.userEmail,
    this.userPhone,
    this.userPhotoUrl,
  });

  final String id;
  final String name;
  final String role;
  final String? email;
  final String? phone;
  final String? address;
  final String? userFullName;
  final String? userEmail;
  final String? userPhone;
  final String? userPhotoUrl;
}
