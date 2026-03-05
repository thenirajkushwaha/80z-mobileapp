class User {
  final String id;
  final String username; // Added username as it might come from backend
  final String email;
  final String name;
  final String mobile;
  final String? dob; // Or DateTime if you prefer
  final String? gender;
  final UserCollege? college; // Changed to UserCollege object
  final Hostel? hostel; // Canteen name (if applicable, e.g., for canteen staff)
  final String? roomNumber;
  final String? profilePic;

  User({
    required this.id,
    required this.username, // Added
    required this.email,
    required this.name,
    required this.mobile,
    this.dob,
    this.gender,
    this.college,
    this.hostel,
    this.roomNumber, // Optional room number for hostel users
    this.profilePic, // Optional profile picture URL
  });

  factory User.fromJson(Map<String, dynamic> json) {
    // Handle different user types (student vs canteen owner)
    final userData = json['user'] as Map<String, dynamic>?;
    if (userData == null) {
      throw FormatException('User data is missing from response');
    }

    // Determine user type and get appropriate ID
    String username;
    if (json.containsKey('student_id')) {
      // Student user
      username = json['student_id'].toString();
    } else if (json.containsKey('owner_id')) {
      // Canteen owner user
      username = json['owner_id'].toString();
    } else {
      throw FormatException(
        'Neither student_id nor owner_id found in response',
      );
    }

    return User(
      id: userData['id'].toString(),
      username: username,
      email: userData['email'] as String,
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      dob: json['dob'] as String?,
      gender: json['gender'] as String?,
      college: json['college'] != null
          ? UserCollege.fromJson(json['college'])
          : null,
      hostel: json['hostel'] != null ? Hostel.fromJson(json['hostel']) : null,
      roomNumber: json['room_number'] as String?,
      profilePic: json['profile_pic'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username, // Include username in toJson for updates
      'email': email,
      'name': name,
      'mobile': mobile,
      'dob': dob,
      'gender': gender,
      'college': college?.toJson(), // Convert college object to JSON
      'hostel': hostel,
      'room_number': roomNumber,
      'profile_pic': profilePic, // Include profile picture in JSON
    };
  }

  // Add copyWith for easier updates
  User copyWith({
    String? id,
    String? username,
    String? email,
    String? name,
    String? mobile,
    String? dob,
    String? gender,
    UserCollege? college,
    Hostel? hostel,
    String? roomNumber,
    String? profilePic,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      college: college ?? this.college,
      hostel: hostel ?? this.hostel,
      roomNumber: roomNumber ?? this.roomNumber,
      profilePic: profilePic ?? this.profilePic,
    );
  }
}

class UserCollege {
  final int id;
  final String name;
  final String? shortcode;

  UserCollege({required this.id, required this.name, this.shortcode});

  factory UserCollege.fromJson(Map<String, dynamic> json) {
    return UserCollege(
      id: json['id'],
      name: json['name'] as String,
      shortcode: json['shortcode'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'shortcode': shortcode};
  }
}

class Hostel {
  final int id;
  final String name;
  final int? college;

  Hostel({required this.id, required this.name, this.college});

  factory Hostel.fromJson(Map<String, dynamic> json) {
    return Hostel(
      id: json['id'],
      name: json['name'] as String,
      college: json['college'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'college': college};
  }
}
