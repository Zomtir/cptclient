// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

import 'package:cptclient/core/client.dart';
import 'package:cptclient/json/acceptance.dart';
import 'package:cptclient/json/affiliation.dart';
import 'package:cptclient/json/confirmation.dart';
import 'package:cptclient/json/course.dart';
import 'package:cptclient/json/credential.dart';
import 'package:cptclient/json/event.dart';
import 'package:cptclient/json/item.dart';
import 'package:cptclient/json/location.dart';
import 'package:cptclient/json/occurrence.dart';
import 'package:cptclient/json/organisation.dart';
import 'package:cptclient/json/session.dart';
import 'package:cptclient/json/user.dart';
import 'package:cptclient/utils/format.dart';
import 'package:cptclient/utils/message.dart';
import 'package:cptclient/utils/result.dart';

Future<Result<List<Event>>> event_list(
  UserSession session, {
  DateTime? begin,
  DateTime? end,
  Location? location,
  Occurrence? occurrence,
  Acceptance? acceptance,
  bool? courseTrue,
  int? courseID,
  int? ownerID,
}) async {
  final response = await client.get(
    uri('/event/list', {
      'begin': formatWebDateTime(begin?.toUtc()),
      'end': formatWebDateTime(end?.toUtc()),
      if (location != null) 'location_id': location.id.toString(),
      if (occurrence != null) 'occurrence': occurrence.name,
      if (acceptance != null) 'acceptance': acceptance.name,
      if (courseTrue != null) 'course_true': courseTrue.toString(),
      if (courseID != null)'course_id': courseID.toString(),
      if (ownerID != null) 'owner_id': ownerID.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Event>.from(it.map((model) => Event.fromJson(model)));
  return Success(list);
}

Future<Result<Event>> event_info(UserSession session, int eventID) async {
  final response = await client.get(
    uri('/event/info', {
      'event_id': eventID.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(Event.fromJson(json.decode(utf8.decode(response.bodyBytes))));
}

Future<Result<Credential>> event_credential(UserSession session, int eventID) async {
  final response = await client.get(
    uri('/event/credential', {
      'event_id': eventID.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  var object = Credential.fromJson(json.decode(utf8.decode(response.bodyBytes)));
  return Success(object);
}

Future<Result> event_create(UserSession session, Event event, {int? courseID}) async {
  final response = await client.post(
    uri('/event/create', {
      'course_id': courseID?.toString(),
    }),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(event),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> event_draft(UserSession session, Event event, int? courseID) async {
  if (event.key.isEmpty) return Failure();

  final response = await client.post(
    uri('/event/draft', {
      'course_id': courseID?.toString(),
    }),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(event),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> event_edit(UserSession session, Event event) async {
  final response = await client.post(
    uri('/event/edit', {
      'event_id': event.id.toString(),
    }),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(event),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<()>> event_delete(UserSession session, Event event) async {
  final response = await client.delete(
    uri('/event/${event.id}/delete', {}),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<()>> event_submit(UserSession session, Event event) async {
  final response = await client.head(
    uri('/event/${event.id}/acceptance/submit', {}),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<()>> event_withdraw(UserSession session, Event event) async {
  final response = await client.head(
    uri('/event/${event.id}/acceptance/withdraw', {}),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> event_acceptance_edit(UserSession session, Event event, Acceptance acceptance) async {
  final response = await client.post(
    uri('/event/${event.id}/acceptance/edit', {
      'event_id': acceptance,
    }),
    headers: {
      'Token': session.token,
    },
    body: utf8.encode(acceptance.toString()),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> event_password_edit(UserSession session, Event event, String password) async {
  if (password.isEmpty) return Failure();

  final response = await client.post(
    uri('/event/password_edit', {
      'event_id': event.id.toString(),
    }),
    headers: {
      'Content-Type': 'text/plain; charset=utf-8',
      'Token': session.token,
    },
    body: utf8.encode(password),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<Course?>> event_course_info(UserSession session, Event event) async {
  final response = await client.get(
    uri('/event/course_info', {
      'event_id': event.id.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();
  var model = json.decode(utf8.decode(response.bodyBytes));
  if (model == null) return Success(null);
  return Success(Course.fromJson(model));
}

Future<Result> event_course_edit(UserSession session, Event event, Course? course) async {
  final response = await client.head(
    uri('/event/course_edit', {
      'event_id': event.id.toString(),
      'course_id': course?.id.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<List<(User, Item, int, int, int)>>> event_statistic_packlist(
  UserSession session,
  Event event,
  int skillID,
) async {
  final response = await client.get(
    uri('/event/statistic_packlist', {
      'event_id': event.id.toString(),
      'skill_id': skillID.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<(User, Item, int, int, int)>.from(
    it.map((model) {
      return (
        User.fromJson(model[0]),
        Item.fromJson(model[1]),
        model[2],
        model[3],
        model[4],
      );
    }),
  );

  return Success(list);
}

Future<Result<List<Affiliation>>> event_statistic_organisation(
  UserSession session,
  Event event,
  Organisation organisation,
) async {
  final response = await client.get(
    uri('/event/statistic_organisation', {
      'event_id': event.id.toString(),
      'organisation_id': organisation.id.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable jlist = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Affiliation>.from(jlist.map((model) => Affiliation.fromJson(model)));
  return Success(list);
}

Future<Result<bool>> event_owner_true(UserSession session, int eventID) async {
  final response = await client.get(
    uri('/regular/event_owner_true', {
      'event_id': eventID.toString(),
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  return Success(json.decode(utf8.decode(response.bodyBytes)) as bool);
}

Future<Result<bool>> event_moderator_true(UserSession session, int eventID) async {
  final response = await client.get(
    uri('/regular/event_moderator_true', {
      'event_id': eventID.toString(),
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  bool isTrue = json.decode(utf8.decode(response.bodyBytes)) as bool;
  return Success(isTrue);
}

Future<Result<bool>> event_bookmark_true(UserSession session, int eventID) async {
  final response = await client.get(
    uri('/regular/event_bookmark_true', {
      'event_id': eventID.toString(),
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  bool isTrue = json.decode(utf8.decode(response.bodyBytes)) as bool;
  return Success(isTrue);
}

Future<Result> event_bookmark_edit(UserSession session, Event event, bool bookmark) async {
  final response = await client.head(
    uri('/regular/event_bookmark_edit', {
      'event_id': event.id.toString(),
      'bookmark': bookmark.toString(),
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<Confirmation?>> event_attendance_registration_info(UserSession session, int eventID, String role) async {
  final response = await client.get(
    uri('/regular/event_attendance_registration_info', {
      'event_id': eventID.toString(),
      'role': role,
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();

  var confirmation = Confirmation.fromNullString(utf8.decode(response.bodyBytes));
  return Success(confirmation);
}

Future<bool> event_attendance_registration_edit(
  UserSession session,
  int eventID,
  String role,
  Confirmation? confirmation,
) async {
  final response = await client.head(
    uri('/regular/event_attendance_registration_edit', {
      'event_id': eventID.toString(),
      'role': role,
      'status': confirmation?.name ?? 'NULL',
    }),
    headers: {
      'Accept': 'application/json; charset=utf-8',
      'Token': session.token,
    },
  );

  return (response.statusCode != 200);
}
