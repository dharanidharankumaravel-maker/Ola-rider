class UserProfile {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String email;
  final String? profileImagePath;
  final String? vehicleModel;
  final String? vehicleNumber;
  final DateTime? dlExpiryDate;
  final DateTime? insuranceExpiryDate;
  final bool isApprovedByAdmin;
  
  // Bank Details
  final String? bankName;
  final String? bankAccountNumber;
  final String? ifscCode;

  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    required this.email,
    this.profileImagePath,
    this.vehicleModel,
    this.vehicleNumber,
    this.dlExpiryDate,
    this.insuranceExpiryDate,
    this.isApprovedByAdmin = true,
    this.bankName,
    this.bankAccountNumber,
    this.ifscCode,
  });

  String get fullName => '$firstName $lastName';
  String get initials => '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? email,
    String? profileImagePath,
    String? vehicleModel,
    String? vehicleNumber,
    DateTime? dlExpiryDate,
    DateTime? insuranceExpiryDate,
    bool? isApprovedByAdmin,
    String? bankName,
    String? bankAccountNumber,
    String? ifscCode,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      dlExpiryDate: dlExpiryDate ?? this.dlExpiryDate,
      insuranceExpiryDate: insuranceExpiryDate ?? this.insuranceExpiryDate,
      isApprovedByAdmin: isApprovedByAdmin ?? this.isApprovedByAdmin,
      bankName: bankName ?? this.bankName,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'phoneNumber': phoneNumber,
      'email': email,
      'profileImagePath': profileImagePath,
      'vehicleModel': vehicleModel,
      'vehicleNumber': vehicleNumber,
      'dlExpiryDate': dlExpiryDate?.toIso8601String(),
      'insuranceExpiryDate': insuranceExpiryDate?.toIso8601String(),
      'isApprovedByAdmin': isApprovedByAdmin,
      'bankName': bankName,
      'bankAccountNumber': bankAccountNumber,
      'ifscCode': ifscCode,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      email: json['email'] ?? '',
      profileImagePath: json['profileImagePath'],
      vehicleModel: json['vehicleModel'],
      vehicleNumber: json['vehicleNumber'],
      dlExpiryDate: json['dlExpiryDate'] != null ? DateTime.parse(json['dlExpiryDate']) : null,
      insuranceExpiryDate: json['insuranceExpiryDate'] != null ? DateTime.parse(json['insuranceExpiryDate']) : null,
      isApprovedByAdmin: json['isApprovedByAdmin'] ?? true,
      bankName: json['bankName'],
      bankAccountNumber: json['bankAccountNumber'],
      ifscCode: json['ifscCode'],
    );
  }
}
