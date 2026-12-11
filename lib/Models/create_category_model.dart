import 'dart:convert';

CreateCategoryResponseModel createCategoryResponseModelFromJson(String str) =>
    CreateCategoryResponseModel.fromJson(json.decode(str));

String createCategoryResponseModelToJson(CreateCategoryResponseModel data) =>
    json.encode(data.toJson());

class CreateCategoryRequestModel {
  int? userId;
  String? accessToken;
  String? title;
  String? description;
  String? image;

  CreateCategoryRequestModel({
    this.userId,
    this.accessToken,
    this.title,
    this.description,
    this.image,
  });

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "access_token": accessToken,
        "title": title,
        "description": description,
        "image": image,
      };
}

class CreateCategoryResponseModel {
  bool? result;
  String? message;
  int? categoryId;

  CreateCategoryResponseModel({
    this.result,
    this.message,
    this.categoryId,
  });

  factory CreateCategoryResponseModel.fromJson(Map<String, dynamic> json) =>
      CreateCategoryResponseModel(
        result: json["result"] ?? false,
        message: json["message"] ?? "",
        categoryId: json["category_id"] ?? json["id"],
      );

  Map<String, dynamic> toJson() => {
        "result": result,
        "message": message,
        "category_id": categoryId,
      };
}
