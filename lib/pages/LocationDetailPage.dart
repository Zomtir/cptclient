import 'package:cptclient/api/location/location.dart' as api;
import 'package:cptclient/json/location.dart';
import 'package:cptclient/json/session.dart';
import 'package:cptclient/l10n/app_localizations.dart';
import 'package:cptclient/material/dialogs/TextEditDialog.dart';
import 'package:cptclient/material/widgets/AppBody.dart';
import 'package:cptclient/material/widgets/AppInfoRow.dart';
import 'package:cptclient/material/widgets/AppTile.dart';
import 'package:cptclient/utils/clipboard.dart';
import 'package:cptclient/utils/message.dart';
import 'package:cptclient/utils/result.dart';
import 'package:flutter/material.dart';

class LocationDetailPage extends StatefulWidget {
  final UserSession session;
  final Location location;

  LocationDetailPage({super.key, required this.session, required this.location});

  @override
  LocationDetailPageState createState() => LocationDetailPageState();
}

class LocationDetailPageState extends State<LocationDetailPage> {

  LocationDetailPageState();

  void submit() async {
    if (widget.location.key.isEmpty) {
      messageText("${AppLocalizations.of(context)!.locationKey} ${AppLocalizations.of(context)!.statusIsInvalid}");
      return;
    }

    if (widget.location.name.isEmpty) {
      messageText("${AppLocalizations.of(context)!.locationName} ${AppLocalizations.of(context)!.statusIsInvalid}");
      return;
    }

    var result = await api.location_edit(widget.session, widget.location);
    if (result is! Success) return;

    Navigator.pop(context);
  }

  void delete() async {
    var result = await api.location_delete(widget.session, widget.location);
    if (result is! Success) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.pageLocationEdit),
        actions: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: delete,
            ),
        ],
      ),
      body: AppBody(
        builder: (context) => [
          AppInfoRow(
            info: AppLocalizations.of(context)!.locationKey,
            child: AppTile(
              child: Text(widget.location.key),
              trailing: [
                IconButton(
                  onPressed: () => clipText(widget.location.key),
                  icon: Icon(Icons.copy),
                ),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => TextEditDialog(
                        initialValue: widget.location.key,
                        minLength: 1,
                        maxLength: 10,
                        onConfirm: (key) {
                          widget.location.key = key;
                          submit();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.locationName,
            child: AppTile(
              child: Text(widget.location.name),
              trailing: [
                IconButton(
                  onPressed: () => clipText(widget.location.name),
                  icon: Icon(Icons.copy),
                ),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => TextEditDialog(
                        initialValue: widget.location.name,
                        minLength: 1,
                        maxLength: 100,
                        onConfirm: (key) {
                          widget.location.name = key;
                          submit();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.locationDescription,
            child: AppTile(
              child: Text(widget.location.description),
              trailing: [
                IconButton(
                  onPressed: () => clipText(widget.location.description),
                  icon: Icon(Icons.copy),
                ),
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => TextEditDialog(
                        initialValue: widget.location.description,
                        minLength: 1,
                        maxLength: 100,
                        onConfirm: (key) {
                          widget.location.description = key;
                          submit();
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
