import 'package:cptclient/api/login.dart' as api;
import 'package:cptclient/core/navigation.dart' as navi;
import 'package:cptclient/core/router.dart' as router;
import 'package:cptclient/l10n/app_localizations.dart';
import 'package:cptclient/material/widgets/AppBody.dart';
import 'package:cptclient/material/widgets/AppButton.dart';
import 'package:cptclient/material/widgets/AppInfoRow.dart';
import 'package:cptclient/material/widgets/MenuSection.dart';
import 'package:cptclient/pages/AboutPage.dart';
import 'package:cptclient/pages/SettingsPage.dart';
import 'package:cptclient/utils/result.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConnectionPage extends StatefulWidget {
  ConnectionPage({super.key});

  @override
  State<StatefulWidget> createState() => ConnectionPageState();
}

class ConnectionPageState extends State<ConnectionPage> {
  late SharedPreferences _prefs;

  final TextEditingController _ctrlServerScheme = TextEditingController();
  final TextEditingController _ctrlServerHost = TextEditingController();
  final TextEditingController _ctrlServerPort = TextEditingController();

  bool? _serverOnline = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _prefs = await SharedPreferences.getInstance();
    _ctrlServerScheme.text = _prefs.getString('ServerScheme')!;
    _ctrlServerHost.text = _prefs.getString('ServerHost')!;
    _ctrlServerPort.text = _prefs.getInt('ServerPort')!.toString();

    _testConnection();
  }

  void _updateServerScheme(String text) {
    _prefs.setString('ServerScheme', text);
    setState(() => _serverOnline = null);
  }

  void _updateServerHost(String text) {
    _prefs.setString('ServerHost', text);
    setState(() => _serverOnline = null);
  }

  void _updateServerPort(String text) {
    var port = int.tryParse(text) ?? 443;
    _prefs.setInt('ServerPort', port);
    setState(() => _serverOnline = null);
  }

  Future<void> _testConnection() async {
    navi.applyServer();
    var result = await api.loadStatus();
    setState(() => _serverOnline = (result is Success));
  }

  void _useConnection() async {
    await _testConnection();
    if (_serverOnline != true) return;
    router.gotoRoute(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.pageConnection),
      ),
      body: AppBody(
        builder: (context) => [
          ListTile(
            title: Text(AppLocalizations.of(context)!.labelServer),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: _testConnection,
                  child: Text(AppLocalizations.of(context)!.labelTest),
                ),
                Icon(
                  Icons.circle,
                  size: 10,
                  color: switch (_serverOnline) {
                    null => Colors.grey,
                    true => Colors.green,
                    false => Colors.red,
                  },
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 65,
                  child: Text(
                    switch (_serverOnline) {
                      null => AppLocalizations.of(context)!.labelUnknown,
                      true => AppLocalizations.of(context)!.labelOnline,
                      false => AppLocalizations.of(context)!.labelOffline,
                    },
                  ),
                ),
              ],
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelServerScheme,
            child: TextField(
              maxLines: 1,
              controller: _ctrlServerScheme,
              onChanged: _updateServerScheme,
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelServerHost,
            child: TextField(
              maxLines: 1,
              controller: _ctrlServerHost,
              onChanged: _updateServerHost,
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelServerPort,
            child: TextField(
              maxLines: 1,
              controller: _ctrlServerPort,
              onChanged: _updateServerPort,
            ),
          ),
          AppButton(
            text: AppLocalizations.of(context)!.actionConnect,
            onPressed: _useConnection,
            leading: Icon(Icons.link),
          ),
          MenuSection(
            title: AppLocalizations.of(context)!.labelMiscellaneous,
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context)!.pageSettings),
                leading: Icon(Icons.settings),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsPage())),
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.pageAbout),
                leading: Icon(Icons.info),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CreditPage())),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
