class Address {
  String city;
  String district;
  String ward;
  String street;
  String country;

  Address({
    required this.city,
    required this.district,
    required this.ward,
    required this.street,
    required this.country,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      city: json["city"] ?? "",
      district: json["district"] ?? "",
      ward: json["ward"] ?? "",
      street: json["street"] ?? "",
      country: json["country"] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "city": city,
      "district": district,
      "ward": ward,
      "street": street,
      "country": country,
    };
  }
  
}


class UserModel {
  String uid;
  String firstName;
  String lastName;
  String email;
  String phone;
  String birthDate;
  String image;
  Address address;

  UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.birthDate,
    required this.image,
    required this.address,
  });

  factory UserModel.fromJson(Map<String, dynamic> json, String uid) {
    return UserModel(
      uid: uid,
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["email"] ?? "",
      phone: json["phone"] ?? "",
      birthDate: json["birthDate"] ?? "",
      image: json["image"] ?? "",
      address: Address.fromJson(json["address"] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "phone": phone,
      "birthDate": birthDate,
      "image": image,
      "address": address.toJson(),
    };
  }
  
}
