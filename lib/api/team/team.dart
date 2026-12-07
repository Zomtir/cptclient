// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

import 'package:cptclient/core/client.dart';
import 'package:cptclient/json/session.dart';
import 'package:cptclient/json/team.dart';
import 'package:cptclient/json/user.dart';
import 'package:cptclient/utils/message.dart';
import 'package:cptclient/utils/result.dart';

Future<Result<List<Team>>> team_all(UserSession session) async {
  final response = await client.get(
    uri('/team/all'),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Team>.from(it.map((model) => Team.fromJson(model)));
  return Success(list);
}

Future<Result<List<Team>>> team_list(UserSession session) async {
  final response = await client.get(
    uri('/team/list'),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<Team>.from(it.map((model) => Team.fromJson(model)));
  return Success(list);
}

Future<Result<Team>> team_info(UserSession session, int teamID) async {
  final response = await client.get(
    uri('/team/info', {
      'team_id': teamID.toString(),
    }),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  var object = Team.fromJson(json.decode(utf8.decode(response.bodyBytes)));
  return Success(object);
}

Future<Result<int>> team_create(UserSession session, Team team) async {
  final response = await client.post(
    uri('/team/create'),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(team),
  );

  if (handleFailedResponse(response)) return Failure();

  int? id = int.tryParse(utf8.decode(response.bodyBytes));
  if (id == null) return Failure();

  return Success(id);
}

Future<Result> team_edit(UserSession session, Team team) async {
  final response = await client.post(
    uri('/team/edit', {
      'team_id': team.id.toString(),
    }),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(team),
  );

  if (handleFailedResponse(response)) return Failure();

  return Success(());
}

Future<Result> team_right_edit(UserSession session, Team team) async {
  final response = await client.post(
    uri('/team_right/edit', {
      'team_id': team.id.toString(),
    }),
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Token': session.token,
    },
    body: json.encode(team.right),
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> team_delete(UserSession session, Team team) async {
  final response = await client.head(
    uri('/team/delete', {
      'team_id': team.id.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result<List<User>>> team_member_list(UserSession session, int teamID) async {
  final response = await client.get(
    uri('/team_member_list', {'team/id': teamID.toString()}),
    headers: {
      'Token': session.token,
      'Accept': 'application/json; charset=utf-8',
    },
  );

  if (handleFailedResponse(response)) return Failure();

  Iterable it = json.decode(utf8.decode(response.bodyBytes));
  var list = List<User>.from(it.map((model) => User.fromJson(model)));
  return Success(list);
}

Future<Result> team_member_add(UserSession session, int teamID, int userID) async {
  final response = await client.head(
    uri('/team_member/add', {
      'team_id': teamID.toString(),
      'user_id' : userID.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}

Future<Result> team_member_remove(UserSession session, int teamID, int userID) async {
  final response = await client.head(
    uri('/team_member/remove', {
      'team_id': teamID.toString(),
      'user_id' : userID.toString(),
    }),
    headers: {
      'Token': session.token,
    },
  );

  if (handleFailedResponse(response)) return Failure();
  return Success(());
}