// ignore_for_file: public_member_api_docs, sort_constructors_first
class ProgramModel {
  final bool? result;
  final String? fullName;
  final List<ProgramsData> programs;
  ProgramModel({
    this.result,
    this.fullName,
    required this.programs,
  });

  factory ProgramModel.fromJson(dynamic json) {
    return ProgramModel(
      programs: json['programs'],
      fullName: json['fullname'],
      result: json['result'],
    );
    // result = json['result'];
    // fullName = json['fullname'];
    // programs = json["programs"];
    // programs = json['programs'].forEach((element) {
    //   programs.add(ProgramsData.fromJson(element));
    // });
  }
}

class ProgramsData {
  final int id;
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

  ProgramsData({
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

  factory ProgramsData.fromJson(dynamic json) => ProgramsData(
      id: json['id'] is int ? json['id'] : (int.tryParse(json['id']?.toString() ?? '') ?? 0),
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
