import 'dart:convert';

ModelDeleteEmployees modelDeleteEmployeesFromJson(String str) => ModelDeleteEmployees.fromJson(json.decode(str));

String modelDeleteEmployeesToJson(ModelDeleteEmployees data) => json.encode(data.toJson());

class ModelDeleteEmployees {
  bool isSuccess;
  String message;
  Data? data; // Tambahkan ini

  ModelDeleteEmployees({
    required this.isSuccess,
    required this.message,
    this.data,
  });

  factory ModelDeleteEmployees.fromJson(Map<String, dynamic> json) => ModelDeleteEmployees(
    isSuccess: json["isSuccess"] ?? false,
    message: json["message"] ?? '',
    data: json["data"] != null ? Data.fromJson(json["data"]) : null,
  );

  Map<String, dynamic> toJson() => {
    "isSuccess": isSuccess,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  int? id;

  Data({this.id});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    id: json["id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
  };
}
