import 'dart:convert';

LibModel libModelFromJson(String str) => LibModel.fromJson(json.decode(str));

String libModelToJson(LibModel data) => json.encode(data.toJson());

class LibModel {
  int? id;
  String? title;
  String? description;
  String? folder;
  String? celebId;
  String? programId;
  List<LibVideo>? videos;
  String? createdAt;

  LibModel({
    this.id,
    this.title,
    this.description,
    this.folder,
    this.celebId,
    this.programId,
    this.videos,
    this.createdAt,
  });

  factory LibModel.fromJson(Map<String, dynamic> json) => LibModel(
        id: json["id"] is int ? json["id"] : int.tryParse(json["id"]?.toString() ?? ''),
        title: json["title"],
        description: json["description"],
        folder: json["folder"],
        celebId: json["celeb_id"]?.toString(),
        programId: json["program_id"]?.toString(),
        videos: json["videos"] == null
            ? []
            : List<LibVideo>.from(
                json["videos"].map((x) => LibVideo.fromJson(x))),
        createdAt: json["created_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "description": description,
        "folder": folder,
        "celeb_id": celebId,
        "program_id": programId,
        "videos": videos == null
            ? []
            : List<dynamic>.from(videos!.map((x) => x.toJson())),
        "created_at": createdAt,
      };
}

class LibVideo {
  int? id;
  String? title;
  String? url;
  String? thumbnail;
  String? duration;

  LibVideo({
    this.id,
    this.title,
    this.url,
    this.thumbnail,
    this.duration,
  });

  factory LibVideo.fromJson(Map<String, dynamic> json) => LibVideo(
        id: json["id"] is int ? json["id"] : int.tryParse(json["id"]?.toString() ?? ''),
        title: json["title"],
        url: json["url"] ?? json["link"],
        thumbnail: json["thumbnail"] ?? json["image"],
        duration: json["duration"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "url": url,
        "thumbnail": thumbnail,
        "duration": duration,
      };
}
