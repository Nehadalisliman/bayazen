class ProgramHomeModel {
  bool? result;
  String? fullName;
  List<ProgramsHomeData> programs = [];

  ProgramHomeModel.fromJson(Map<String, dynamic> json) {
    result = json['result'];
    fullName = json['fullname'];
    json['programs'].forEach((element) {
      programs.add(ProgramsHomeData.fromJson(element));
    });
  }
}

class ProgramsHomeData {
  final dynamic id;
  final String? documentId;
  final String? name;
  final String image;
  final String description;
  final String? teacherId;
  final String? teacherEmail;
  final String? instructor;
  final String? category;
  final String? level;
  final String? price;
  final String? status;
  final List<dynamic>? sections;

  String get courseKey => (documentId != null && documentId!.isNotEmpty) ? documentId! : id.toString();

  ProgramsHomeData({
    required this.id,
    this.documentId,
    this.name,
    required this.image,
    required this.description,
    this.teacherId,
    this.teacherEmail,
    this.instructor,
    this.category,
    this.level,
    this.price,
    this.status,
    this.sections,
  });

  factory ProgramsHomeData.fromJson(Map<String, dynamic> json) =>
      ProgramsHomeData(
          id: json['id'] ?? 0,
          documentId: json['documentId']?.toString() ?? json['docId']?.toString() ?? json['id']?.toString(),
          name: json['name'] ?? json['title'] ?? "",
          image: json['image'] ?? "",
          description: json['description'] ?? "",
          teacherId: json['teacherId']?.toString() ?? json['teacherUid']?.toString() ?? json['teacherEmail']?.toString(),
          teacherEmail: json['teacherEmail']?.toString(),
          instructor: json['instructor']?.toString(),
          category: json['category']?.toString(),
          level: json['level']?.toString(),
          price: json['price']?.toString(),
          status: json['status']?.toString(),
          sections: json['sections'] as List<dynamic>?);
}
