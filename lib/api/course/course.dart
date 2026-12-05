// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

import 'package:cptclient/core/client.dart';
import 'package:cptclient/json/club.dart';
import 'package:cptclient/json/course.dart';
import 'package:cptclient/json/event.dart';
import 'package:cptclient/json/requirement.dart';
import 'package:cptclient/json/session.dart';
import 'package:cptclient/json/user.dart';
import 'package:cptclient/utils/message.dart';
import 'package:cptclient/utils/result.dart';

Future<Result<List<Course>>> course_all(UserSession session, {User? user, bool? active, bool? public}) async {
  final response = await client.get(
    uri('/course/all', {
      if (user != null) 'mod_id': user.id.toString(),
      if (active != null) 'active': active.toString(),
      if (public != null) 'public': public.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Course>.from(it.map((model) => Course.fromJson(model)));
  return Success(list);
}

Future<Result<List<Course>>> course_list(UserSession session) async {
  final response = await client.get(
    uri('/course/list', {
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Course>.from(it.map((model) => Course.fromJson(model)));
  return Success(list);
}

Future<Result<List<Course>>> course_public() async {
  final response = await client.get(
    uri('/course/public', {
    }),
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Course>.from(it.map((model) => Course.fromJson(model)));
  return Success(list);
}

Future<Result> course_create(UserSession session, Course course) async {
  final response = await client.post(
    uri('/course/create'),
    headers: {
      'Token': session.token,
      'Content-Type': 'application/json; charset=utf-8',
    },
    body: json.encode(course),
  );

  if (handleFailedResponse(response)) return Failure();

  return Success(());
}

Future<Result> course_edit(UserSession session, Course course) async {
  final response = await client.post(
    uri('/course/edit', {
      'course_id': course.id.toString(),
    }),
    headers: {
      'Token': session.token,
      'Content-Type': 'application/json; charset=utf-8',
    },
    body: json.encode(course),
  );

  if (handleFailedResponse(response)) return Failure();

  return Success(());
}

Future<Result> course_delete(UserSession session, Course course) async {
  final response = await client.head(
    uri('/course/delete', {'course_id': course.id.toString()}),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  return Success(());
}

Future<Result<List<Requirement>>> course_requirement_list(UserSession session, Course course) async {
  final response = await client.get(
    uri('/course/requirement_list', {
      'course_id': course.id.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Requirement>.from(it.map((model) => Requirement.fromJson(model)));
  return Success(list);
}

Future<Result> course_requirement_add(UserSession session, Requirement requirement) async {
  final response = await client.head(
    uri('/course/requirement_add', {
      'course_id': requirement.course!.id.toString(),
      'skill_id': requirement.skill!.id.toString(),
      'rank': requirement.rank.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> course_requirement_remove(UserSession session, Requirement requirement) async {
  final response = await client.head(
    uri('/course/requirement_remove', {
      'requirement_id': requirement.id.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<int?>> course_club_info(UserSession session, Course course) async {
  final response = await client.get(
    uri('/course/club_info', {
      'course_id': course.id.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  int? club_id = json.decode(utf8.decode(response.bodyBytes));
  return Success(club_id);
}

Future<Result> course_club_edit(UserSession session, Course course, Club? club) async {
  final response = await client.head(
    uri('/course/club_edit', {
      'course_id': course.id.toString(),
      'club_id': club?.id.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<List<(Event, int, int, int, int)>>> course_statistic_class(UserSession session, int courseID) async {
  final response = await client.get(
    uri('/course/statistic_class', {
      'course_id': courseID.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<(Event, int, int, int, int)>.from(
    it.map(
      (model) => (
        Event.fromJson(model[0]),
        model[1],
        model[2],
        model[3],
        model[4],
      ),
    ),
  );
  return Success(list);
}

Future<Result<List<(User, int)>>> course_statistic_attendance(UserSession session, int courseID, String role) async {
  final response = await client.get(
    uri('/course/statistic_attendance', {
      'course_id': courseID.toString(),
      'role': role,
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<(User, int)>.from(it.map((model) => (User.fromJson(model[0]), model[1])));
  return Success(list);
}

Future<Result<List<Event>>> course_statistic_attendance1(
  UserSession session,
  int courseID,
  int userID,
  String role,
) async {
  final response = await client.get(
    uri('/course/statistic_attendance1', {
      'course_id': courseID.toString(),
      'user_id': userID.toString(),
      'role': role,
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Event>.from(it.map((model) => Event.fromJson(model)));
  return Success(list);
}
