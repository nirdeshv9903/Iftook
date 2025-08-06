class User {
  Location? location;
  PanDetails? panDetails;
  BankDetails? bankDetails; // Added bank details
  GovernmentDocuments? governmentDocuments; // Added government documents
  Earnings? earnings;
  String? sId;
  String? name;
  String? email;
  String? dob;
  String? gender;
  String? interestedIn;
  String? about;
  String? profession;
  String? height;
  List<String>? languages;
  List<String>? photos;
  List<String>? wishlist;
  List<String>? interests;
  bool? isOnline;
  String? role;
  List<Null>? likes;
  List<Null>? dislikes;
  List<Null>? matches;
  String? createdAt;
  String? updatedAt;
  dynamic iV;
  dynamic walletBalance; // Change to dynamic to handle both int and double
  double blockedFunds;
  bool? isBlocked;
  String? blockReason;
  bool? isPromoted;
  String? promotionEndTime;
  String? activePromotionId;
  dynamic? averageRating;
  List<Reviews>? reviews;
  bool? isFriend;
  // Add earnings enable/disable fields for direct access (optional, for convenience)
  bool? chatEnabled;
  bool? voiceEnabled;
  bool? videoEnabled;
  bool? liveEnabled;
  bool? instaTalkEnabled;
  bool? subscriptionEnabled;
  // New earningsEnabled object
  Map<String, bool>? earningsEnabled;
  
  // Blocked users list
  List<String>? blockedUsers;
  
  // Reports made by this user
  List<Report>? reports;

  User({
    this.location,
    this.panDetails,
    this.bankDetails, // Added bank details
    this.governmentDocuments, // Added government documents
    this.earnings,
    this.sId,
    this.name,
    this.email,
    this.dob,
    this.gender,
    this.interestedIn,
    this.about,
    this.profession,
    this.height,
    this.languages,
    this.photos,
    this.interests,
    this.isOnline,
    this.role,
    this.likes,
    this.dislikes,
    this.matches,
    this.createdAt,
    this.updatedAt,
    this.iV,
    this.walletBalance = 0,
    this.blockedFunds = 0,
    this.isBlocked,
    this.blockReason,
    this.isPromoted,
    this.promotionEndTime,
    this.activePromotionId,
    this.averageRating,
    this.isFriend,
    this.reviews,
    this.wishlist,
    this.chatEnabled,
    this.voiceEnabled,
    this.videoEnabled,
    this.liveEnabled,
    this.instaTalkEnabled,
    this.subscriptionEnabled,
    this.earningsEnabled,
  });

  User.fromJson(Map<String, dynamic> json)
      : walletBalance = json['walletBalance'] != null
            ? (json['walletBalance'] as num).toDouble()
            : 0.0,
        blockedFunds = json['blockedFunds'] != null
            ? (json['blockedFunds'] as num).toDouble()
            : 0.0 {
    location = json['location'] != null
        ? new Location.fromJson(json['location'])
        : null;
    panDetails = json['panDetails'] != null
        ? new PanDetails.fromJson(json['panDetails'])
        : null;
    bankDetails = json['bankDetails'] != null
        ? new BankDetails.fromJson(json['bankDetails'])
        : null;
    governmentDocuments = json['governmentDocuments'] != null
        ? new GovernmentDocuments.fromJson(json['governmentDocuments'])
        : null;
    earnings = json['earnings'] != null
        ? Earnings.fromJson(json['earnings'])
        : Earnings(
            chat: 150,
            voice: 300,
            video: 450,
            live: 5,
            subscription: 700,
          );
    sId = json['_id'];
    name = json['name'];
    isFriend = json['isFriend'];
    email = json['email'];
    dob = json['dob'];
    gender = json['gender'];
    interestedIn = json['interestedIn'];
    about = json['about'];
    profession = json['profession'];
    height = json['height'];

    // More robust list parsing
    languages = (json['languages'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    photos =
        (json['photos'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
            [];
    wishlist = (json['wishlist'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];
    interests = (json['interests'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    isOnline = json['isOnline'];
    role = json['role'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
    // walletBalance = json['walletBalance'] != null
    //     ? (json['walletBalance'] as num).toDouble()
    //     : 0.0;
    // blockedFunds = json['blockedFunds'] != null
    //     ? (json['blockedFunds'] as num).toDouble()
    //     : 0.0;
    isBlocked = json['isBlocked'];
    blockReason = json['blockReason'];
    isPromoted = json['isPromoted'];
    promotionEndTime = json['promotionEndTime'];
    activePromotionId = json['activePromotionId'];
    averageRating = json['averageRating'];
    if (json['reviews'] != null) {
      reviews = <Reviews>[];
      json['reviews'].forEach((v) {
        reviews!.add(new Reviews.fromJson(v));
      });
    }
    // Extract enable/disable flags from earningsEnabled if present
    print('🔄 [User Model] Raw earnings from JSON: ${json['earnings']}');
    print('🔄 [User Model] Raw earningsEnabled from JSON: ${json['earningsEnabled']}');
    
    // Parse earningsEnabled object
    if (json['earningsEnabled'] != null) {
      earningsEnabled = Map<String, bool>.from(json['earningsEnabled']);
      print('🔄 [User Model] Parsed earningsEnabled: $earningsEnabled');
      
      // Set individual toggle values from earningsEnabled
      chatEnabled = earningsEnabled?['chat'] ?? true;
      voiceEnabled = earningsEnabled?['voice'] ?? true;
      videoEnabled = earningsEnabled?['video'] ?? true;
      liveEnabled = earningsEnabled?['live'] ?? true;
      instaTalkEnabled = earningsEnabled?['instaTalk'] ?? true;
      subscriptionEnabled = earningsEnabled?['subscription'] ?? true;
    } else {
      // Fallback to old earnings format if earningsEnabled doesn't exist
      chatEnabled = json['earnings']?['chatEnabled'] ?? true;
      voiceEnabled = json['earnings']?['voiceEnabled'] ?? true;
      videoEnabled = json['earnings']?['videoEnabled'] ?? true;
      liveEnabled = json['earnings']?['liveEnabled'] ?? true;
      instaTalkEnabled = json['earnings']?['instaTalkEnabled'] ?? true;
      subscriptionEnabled = json['earnings']?['subscriptionEnabled'] ?? true;
    }
    
    // Ensure earningsEnabled is always set for consistency
    if (earningsEnabled == null) {
      earningsEnabled = {
        'chat': chatEnabled ?? true,
        'voice': voiceEnabled ?? true,
        'video': videoEnabled ?? true,
        'live': liveEnabled ?? true,
        'instaTalk': instaTalkEnabled ?? true,
        'subscription': subscriptionEnabled ?? true,
      };
    }
    
    print('🔄 [User Model] Final toggle values after parsing:');
    print('  - chatEnabled: $chatEnabled');
    print('  - voiceEnabled: $voiceEnabled');
    print('  - videoEnabled: $videoEnabled');
    print('  - liveEnabled: $liveEnabled');
    print('  - instaTalkEnabled: $instaTalkEnabled');
    print('  - subscriptionEnabled: $subscriptionEnabled');
    
    // Parse blocked users and reports
    blockedUsers = json['blockedUsers'] != null ? List<String>.from(json['blockedUsers']) : null;
    reports = json['reports'] != null ? List<Report>.from(json['reports'].map((x) => Report.fromJson(x))) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.location != null) {
      data['location'] = this.location!.toJson();
    }
    if (this.panDetails != null) {
      data['panDetails'] = this.panDetails!.toJson();
    }
    if (this.bankDetails != null) {
      data['bankDetails'] =
          this.bankDetails!.toJson(); // Added bank details serialization
    }
    if (this.earnings != null) {
      data['earnings'] = this.earnings!.toJson();
      // Add enable/disable flags to earnings map
      data['earnings']['chatEnabled'] = this.chatEnabled;
      data['earnings']['voiceEnabled'] = this.voiceEnabled;
      data['earnings']['videoEnabled'] = this.videoEnabled;
      data['earnings']['liveEnabled'] = this.liveEnabled;
      data['earnings']['instaTalkEnabled'] = this.instaTalkEnabled;
      data['earnings']['subscriptionEnabled'] = this.subscriptionEnabled;
    }
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['email'] = this.email;
    data['dob'] = this.dob;
    data['gender'] = this.gender;
    data['interestedIn'] = this.interestedIn;
    data['about'] = this.about;
    data['profession'] = this.profession;
    data['height'] = this.height;
    data['languages'] = this.languages;
    data['isFriend'] = this.isFriend;
    data['photos'] = this.photos;
    data['wishlist'] = this.wishlist;
    data['interests'] = this.interests;
    data['isOnline'] = this.isOnline;
    data['role'] = this.role;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    data['walletBalance'] = this.walletBalance;
    data['blockedFunds'] = this.blockedFunds;
    data['isBlocked'] = this.isBlocked;
    data['blockReason'] = this.blockReason;
    data['isPromoted'] = this.isPromoted;
    data['averageRating'] = this.averageRating;
    if (this.reviews != null) {
      data['reviews'] = this.reviews!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  User copyWith({
    String? sId,
    String? name,
    String? email,
    String? phone,
    String? dob,
    String? gender,
    String? profession,
    bool? isFriend,
    List<String>? photos,
    Location? location,
  }) {
    return User(
      sId: sId ?? this.sId,
      name: name ?? this.name,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      profession: profession ?? this.profession,
      isFriend: isFriend ?? this.isFriend,
      photos: photos ?? this.photos,
      location: location ?? this.location,
    );
  }
}

class Location {
  String? country;
  String? state;
  String? city;

  Location({this.country, this.state, this.city});

  Location.fromJson(Map<String, dynamic> json) {
    country = json['country'];
    state = json['state'];
    city = json['city'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['country'] = this.country;
    data['state'] = this.state;
    data['city'] = this.city;
    return data;
  }
}

class PanDetails {
  String? panNumber;
  String? panImage;

  PanDetails({this.panNumber, this.panImage});

  PanDetails.fromJson(Map<String, dynamic> json) {
    panNumber = json['panNumber'];
    panImage = json['panImage'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['panNumber'] = this.panNumber;
    data['panImage'] = this.panImage;
    return data;
  }
}

class Earnings {
  final num chat;
  final num voice;
  final num video;
  final num live;
  final num subscription;
  // Add enable/disable fields
  final bool chatEnabled;
  final bool voiceEnabled;
  final bool videoEnabled;
  final bool liveEnabled;
  final bool instaTalkEnabled;
  final bool subscriptionEnabled;

  Earnings({
    this.chat = 150,
    this.voice = 300,
    this.video = 450,
    this.live = 5,
    this.subscription = 700,
    this.chatEnabled = true,
    this.voiceEnabled = true,
    this.videoEnabled = true,
    this.liveEnabled = true,
    this.instaTalkEnabled = true,
    this.subscriptionEnabled = true,
  });

  factory Earnings.fromJson(Map<String, dynamic> json) {
    return Earnings(
      chat: json['chat'] ?? 150,
      voice: json['voice'] ?? 300,
      video: json['video'] ?? 450,
      live: json['live'] ?? 5,
      subscription: json['subscription'] ?? 700,
      chatEnabled: json['chatEnabled'] ?? true,
      voiceEnabled: json['voiceEnabled'] ?? true,
      videoEnabled: json['videoEnabled'] ?? true,
      liveEnabled: json['liveEnabled'] ?? true,
      instaTalkEnabled: json['instaTalkEnabled'] ?? true,
      subscriptionEnabled: json['subscriptionEnabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chat': chat,
      'voice': voice,
      'video': video,
      'live': live,
      'subscription': subscription,
      'chatEnabled': chatEnabled,
      'voiceEnabled': voiceEnabled,
      'videoEnabled': videoEnabled,
      'liveEnabled': liveEnabled,
      'instaTalkEnabled': instaTalkEnabled,
      'subscriptionEnabled': subscriptionEnabled,
    };
  }

  // Add toDouble methods for safe conversion
  double get chatRate => chat.toDouble();
  double get voiceRate => voice.toDouble();
  double get videoRate => video.toDouble();
  double get liveRate => live.toDouble();
  double get subscriptionRate => subscription.toDouble();
}

class Reviews {
  String? user;
  dynamic rating;
  String? comment;
  String? sId;
  String? createdAt;

  Reviews({this.user, this.rating, this.comment, this.sId, this.createdAt});

  Reviews.fromJson(Map<String, dynamic> json) {
    user = json['user'];
    rating = json['rating'];
    comment = json['comment'];
    sId = json['_id'];
    createdAt = json['createdAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user'] = this.user;
    data['rating'] = this.rating;
    data['comment'] = this.comment;
    data['_id'] = this.sId;
    data['createdAt'] = this.createdAt;
    return data;
  }
}

class UserEarnings {
  final double chat;
  final double voice;
  final double video;
  final double live;
  final double subscription;

  UserEarnings({
    this.chat = 140,
    this.voice = 290,
    this.video = 440,
    this.live = 5,
    this.subscription = 700,
  });

  factory UserEarnings.fromJson(Map<String, dynamic> json) {
    return UserEarnings(
      chat: (json['chat'] ?? 140).toDouble(),
      voice: (json['voice'] ?? 290).toDouble(),
      video: (json['video'] ?? 440).toDouble(),
      live: (json['live'] ?? 5).toDouble(),
      subscription: (json['subscription'] ?? 700).toDouble(),
    );
  }
}

// Added new class for bank details
class BankDetails {
  String? accountType;
  String? accountHolderName;
  String? bankName;
  String? accountNumber;
  // For Indian Banks
  String? ifscCode;
  // For International Banks
  String? swiftCode;
  String? iban;
  String? routingNumber;
  bool? isVerified;

  BankDetails({
    this.accountType,
    this.accountHolderName,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.swiftCode,
    this.iban,
    this.routingNumber,
    this.isVerified = false,
  });

  BankDetails.fromJson(Map<String, dynamic> json) {
    accountType = json['accountType'];
    accountHolderName = json['accountHolderName'];
    bankName = json['bankName'];
    accountNumber = json['accountNumber'];
    ifscCode = json['ifscCode'];
    swiftCode = json['swiftCode'];
    iban = json['iban'];
    routingNumber = json['routingNumber'];
    isVerified = json['isVerified'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['accountType'] = this.accountType;
    data['accountHolderName'] = this.accountHolderName;
    data['bankName'] = this.bankName;
    data['accountNumber'] = this.accountNumber;
    if (this.ifscCode != null) data['ifscCode'] = this.ifscCode;
    if (this.swiftCode != null) data['swiftCode'] = this.swiftCode;
    if (this.iban != null) data['iban'] = this.iban;
    if (this.routingNumber != null) data['routingNumber'] = this.routingNumber;
    data['isVerified'] = this.isVerified;
    return data;
  }
}

class GovernmentDocuments {
  String? documentType;
  String? documentNumber;
  String? documentImage;
  String? expiryDate;
  bool? isVerified;
  String? country;
  String? verificationDate;
  String? verificationNotes;

  GovernmentDocuments({
    this.documentType,
    this.documentNumber,
    this.documentImage,
    this.expiryDate,
    this.isVerified = false,
    this.country,
    this.verificationDate,
    this.verificationNotes,
  });

  GovernmentDocuments.fromJson(Map<String, dynamic> json) {
    documentType = json['documentType'];
    documentNumber = json['documentNumber'];
    documentImage = json['documentImage'];
    expiryDate = json['expiryDate'];
    isVerified = json['isVerified'] ?? false;
    country = json['country'];
    verificationDate = json['verificationDate'];
    verificationNotes = json['verificationNotes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['documentType'] = this.documentType;
    data['documentNumber'] = this.documentNumber;
    data['documentImage'] = this.documentImage;
    data['expiryDate'] = this.expiryDate;
    data['isVerified'] = this.isVerified;
    data['country'] = this.country;
    data['verificationDate'] = this.verificationDate;
    data['verificationNotes'] = this.verificationNotes;
    return data;
  }
}

class Report {
  String? reportedUser;
  String? reason;
  String? description;
  String? category;
  String? createdAt;
  String? status;
  String? adminNotes;

  Report({
    this.reportedUser,
    this.reason,
    this.description,
    this.category,
    this.createdAt,
    this.status,
    this.adminNotes,
  });

  Report.fromJson(Map<String, dynamic> json) {
    reportedUser = json['reportedUser'];
    reason = json['reason'];
    description = json['description'];
    category = json['category'];
    createdAt = json['createdAt'];
    status = json['status'];
    adminNotes = json['adminNotes'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['reportedUser'] = this.reportedUser;
    data['reason'] = this.reason;
    data['description'] = this.description;
    data['category'] = this.category;
    data['createdAt'] = this.createdAt;
    data['status'] = this.status;
    data['adminNotes'] = this.adminNotes;
    return data;
  }
}
