// To parse this JSON data, do
//
//     final modelEditEmployees = modelEditEmployeesFromJson(jsonString);

import 'dart:convert';

ModelEditEmployees modelEditEmployeesFromJson(String str) => ModelEditEmployees.fromJson(json.decode(str));

String modelEditEmployeesToJson(ModelEditEmployees data) => json.encode(data.toJson());

class ModelEditEmployees {
  bool isSuccess;
  String message;

  ModelEditEmployees({
    required this.isSuccess,
    required this.message,
  });

  factory ModelEditEmployees.fromJson(Map<String, dynamic> json) => ModelEditEmployees(
    isSuccess: json["isSuccess"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "isSuccess": isSuccess,
    "message": message,
  };
}