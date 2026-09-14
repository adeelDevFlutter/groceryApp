// lib/core/helpers/appwrite_query_builder.dart
import 'dart:convert';

class Q {
  static String equal(String attribute, dynamic value) {
    return Uri.encodeComponent(
        jsonEncode(["equal", attribute, value]));
  }

  static String notEqual(String attribute, dynamic value) {
    return Uri.encodeComponent(
        jsonEncode(["notEqual", attribute, value]));
  }

  static String limit(int n) {
    return Uri.encodeComponent(jsonEncode(["limit", n]));
  }

  static String offset(int n) {
    return Uri.encodeComponent(jsonEncode(["offset", n]));
  }

  static String orderDesc(String attribute) {
    return Uri.encodeComponent(jsonEncode(["orderDesc", attribute]));
  }

  static String orderAsc(String attribute) {
    return Uri.encodeComponent(jsonEncode(["orderAsc", attribute]));
  }

  static String search(String attribute, String query) {
    return Uri.encodeComponent(
        jsonEncode(["search", attribute, query]));
  }

  static String contains(String attribute, dynamic value) {
    return Uri.encodeComponent(
        jsonEncode(["contains", attribute, value]));
  }

  static String greaterThan(String attribute, dynamic value) {
    return Uri.encodeComponent(
        jsonEncode(["greaterThan", attribute, value]));
  }

  static String lessThan(String attribute, dynamic value) {
    return Uri.encodeComponent(
        jsonEncode(["lessThan", attribute, value]));
  }
}