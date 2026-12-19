import 'package:cptclient/core/navigation.dart' as navi;
import 'package:cptclient/json/language.dart';
import 'package:cptclient/l10n/app_localizations.dart';
import 'package:cptclient/material/widgets/AppBody.dart';
import 'package:cptclient/material/widgets/AppInfoRow.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  SettingsPage({super.key});

  @override
  State<StatefulWidget> createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  late SharedPreferences _prefs;

  Language? _ctrlLanguage;
  String? _ctrlDateFormat;
  final TextEditingController _ctrlClientScheme = TextEditingController();
  final TextEditingController _ctrlClientHost = TextEditingController();
  final TextEditingController _ctrlClientPort = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    _prefs = await SharedPreferences.getInstance();

    setState(() {
      _ctrlLanguage = Language(Locale(_prefs.getString('Language')!));
      _ctrlDateFormat = _prefs.getString('DateFormat')!;

      _ctrlClientScheme.text = _prefs.getString('ClientScheme')!;
      _ctrlClientHost.text = _prefs.getString('ClientHost')!;
      _ctrlClientPort.text = _prefs.getInt('ClientPort')!.toString();
    });
  }

  void _updateClientScheme(String text) {
    _prefs.setString('ClientScheme', text);
  }

  void _updateClientHost(String text) {
    _prefs.setString('ClientHost', text);
  }

  void _updateClientPort(String text) {
    var port = int.tryParse(text) ?? 443;
    _prefs.setInt('ClientPort', port);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.pageSettings),
      ),
      body: AppBody(
        builder: (context) => [
          ListTile(
            title: Text(AppLocalizations.of(context)!.labelLocalization),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelLanguage,
            child: DropdownButton<Language>(
              value: _ctrlLanguage,
              icon: Icon(Icons.arrow_downward),
              iconSize: 24,
              elevation: 16,
              style: TextStyle(color: Colors.grey),
              isExpanded: true,
              underline: Container(
                height: 2,
                color: Colors.grey,
              ),
              onChanged: (Language? language) async {
                if (language == null) return;
                await _prefs.setString('Language', language.locale.languageCode);
                navi.applyLocale(context);
                setState(() => _ctrlLanguage = language);
              },
              items: Language.entries.map<DropdownMenuItem<Language>>((Language l) {
                return DropdownMenuItem<Language>(
                  value: l,
                  child: Text(l.localizedName(context)),
                );
              }).toList(),
              //selectedItemBuilder,
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelDateFormat,
            child: DropdownButton<String>(
              value: _ctrlDateFormat,
              icon: Icon(Icons.arrow_downward),
              iconSize: 24,
              elevation: 16,
              style: TextStyle(color: Colors.grey),
              isExpanded: true,
              underline: Container(
                height: 2,
                color: Colors.grey,
              ),
              onChanged: (String? fmt) async {
                if (fmt == null) return;
                await _prefs.setString('DateFormat', fmt);
                setState(() => _ctrlDateFormat = fmt);
              },
              items: ["ISO", "EU", "US"].map<DropdownMenuItem<String>>((String df) {
                return DropdownMenuItem<String>(
                  value: df,
                  child: Text(df),
                );
              }).toList(),
            ),
          ),
          ListTile(
            title: Text(AppLocalizations.of(context)!.labelClient),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelClientScheme,
            child: TextField(
              maxLines: 1,
              controller: _ctrlClientScheme,
              onChanged: _updateClientScheme,
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelClientHost,
            child: TextField(
              maxLines: 1,
              controller: _ctrlClientHost,
              onChanged: _updateClientHost,
            ),
          ),
          AppInfoRow(
            info: AppLocalizations.of(context)!.labelClientPort,
            child: TextField(
              maxLines: 1,
              controller: _ctrlClientPort,
              onChanged: _updateClientPort,
            ),
          ),
        ],
      ),
    );
  }
}
