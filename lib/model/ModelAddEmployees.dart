// To parse this JSON data, do
//
//     final modelAddEmployees = modelAddEmployeesFromJson(jsonString);

import 'dart:convert';

ModelAddEmployees modelAddEmployeesFromJson(String str) => ModelAddEmployees.fromJson(json.decode(str));

String modelAddEmployeesToJson(ModelAddEmployees data) => json.encode(data.toJson());

class ModelAddEmployees {
  bool isSuccess;
  String message;

  ModelAddEmployees({
    required this.isSuccess,
    required this.message,
  });

  factory ModelAddEmployees.fromJson(Map<String, dynamic> json) => ModelAddEmployees(
    isSuccess: json["isSuccess"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "isSuccess": isSuccess,
    "message": message,
  };
}