import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    if (localizations != null) {
      return localizations;
    }

    final Locale locale = Localizations.maybeLocaleOf(context) ?? const Locale('de');
    return AppLocalizations(locale);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final List<Locale> supportedLocales = <Locale>[const Locale('de')];

  static const LocalizationsDelegate<MaterialLocalizations> materialDelegate =
      GlobalMaterialLocalizations.delegate;
  static const LocalizationsDelegate<WidgetsLocalizations> widgetsDelegate =
      GlobalWidgetsLocalizations.delegate;
  static const LocalizationsDelegate<CupertinoLocalizations> cupertinoDelegate =
      GlobalCupertinoLocalizations.delegate;

  static Map<String, String> _localizedStrings = <String, String>{};

  String get appTitle => _localizedStrings['appTitle'] ?? 'Accounts';
  String get accounts => _localizedStrings['accounts'] ?? 'Accounts';
  String get addAccountTitle =>
      _localizedStrings['addAccountTitle'] ?? 'Neues Element hinzufügen';
  String get accountNameHint =>
      _localizedStrings['accountNameHint'] ?? 'Text eingeben';
  String get editAccountTitle =>
      _localizedStrings['editAccountTitle'] ?? 'Account bearbeiten';
  String get accountNameLabel =>
      _localizedStrings['accountNameLabel'] ?? 'Account-Name';
  String get accountExists =>
      _localizedStrings['accountExists'] ?? 'Dieser Account existiert bereits';
  String get savedEntries =>
      _localizedStrings['savedEntries'] ?? 'Gespeicherte Einträge:';
  String get noEntries =>
      _localizedStrings['noEntries'] ?? 'Noch keine Einträge vorhanden.';
  String get loadingEntries =>
      _localizedStrings['loadingEntries'] ?? 'Daten werden geladen...';
  String get deleteAccountTitle =>
      _localizedStrings['deleteAccountTitle'] ?? 'Account löschen';
  String get deleteAccountConfirm =>
      _localizedStrings['deleteAccountConfirm'] ??
      'Möchten Sie den Account "{accountName}" und alle zugehörigen Chars löschen? Dies kann nicht rückgängig gemacht werden.';
  String get charsList => _localizedStrings['charsList'] ?? 'Chars Liste:';
  String get loadingChars =>
      _localizedStrings['loadingChars'] ?? 'Chars werden geladen...';
  String get noChars =>
      _localizedStrings['noChars'] ?? 'Noch keine Chars vorhanden.';
  String get addCharTitle =>
      _localizedStrings['addCharTitle'] ?? 'Neues Char hinzufügen';
  String get charNameHint =>
      _localizedStrings['charNameHint'] ?? 'Char eingeben';
  String get editCharTitle =>
      _localizedStrings['editCharTitle'] ?? 'Char bearbeiten';
  String get charNameLabel => _localizedStrings['charNameLabel'] ?? 'Char-Name';
  String get charNameRequired =>
      _localizedStrings['charNameRequired'] ?? 'Name darf nicht leer sein';
  String get charNameExists =>
      _localizedStrings['charNameExists'] ?? 'Dieser Char existiert bereits';
  String get cancel => _localizedStrings['cancel'] ?? 'Abbrechen';
  String get save => _localizedStrings['save'] ?? 'Speichern';
  String get delete => _localizedStrings['delete'] ?? 'Löschen';
  String get close => _localizedStrings['close'] ?? 'Schließen';
  String get deleteCharTitle =>
      _localizedStrings['deleteCharTitle'] ?? 'Char löschen';
  String get deleteCharConfirm =>
      _localizedStrings['deleteCharConfirm'] ??
      'Möchten Sie den Char "{charName}" und alle zugehörigen Daten löschen? Dies kann nicht rückgängig gemacht werden.';
  String get deleteCharConfirmDetail =>
      _localizedStrings['deleteCharConfirmDetail'] ??
      'Soll der Char "{charName}" inklusive aller zugehörigen Slot- und Draconic-Daten gelöscht werden? Dies kann nicht rückgängig gemacht werden.';
  String get tooltipAddChar =>
      _localizedStrings['tooltipAddChar'] ?? 'Neues Char hinzufügen';
  String get detailTitle =>
      _localizedStrings['detailTitle'] ?? 'Detail: {charName}';
  String get deleteCharTooltip =>
      _localizedStrings['deleteCharTooltip'] ?? 'Char löschen';
  String get exportDataTitle =>
      _localizedStrings['exportDataTitle'] ?? 'Daten exportieren';
  String get exportSuccess =>
      _localizedStrings['exportSuccess'] ?? 'Datei gespeichert unter:\n{path}';
  String get exportError =>
      _localizedStrings['exportError'] ??
      'Fehler beim Speichern der Datei:\n{error}';
  String get importDataTitle =>
      _localizedStrings['importDataTitle'] ?? 'Daten importieren';
  String get jsonFilePathLabel =>
      _localizedStrings['jsonFilePathLabel'] ?? 'Pfad zur JSON-Datei';
  String get jsonFilePathHint =>
      _localizedStrings['jsonFilePathHint'] ?? 'C:\\path\\to\\export.json';
  String get jsonPathHelp =>
      _localizedStrings['jsonPathHelp'] ??
      'Geben Sie den Pfad zur Exportdatei an. Alternativ können Sie JSON direkt einfügen.';
  String get jsonPasteLabel =>
      _localizedStrings['jsonPasteLabel'] ?? 'Optional: JSON hier einfügen';
  String get jsonImportHelp =>
      _localizedStrings['jsonImportHelp'] ??
      'Importiert die Daten aus dem JSON-Export. Bestehende Daten können überschrieben werden.';
  String get pathOrJsonRequired =>
      _localizedStrings['pathOrJsonRequired'] ??
      'Bitte geben Sie einen Pfad oder JSON-Text an';
  String get readFileError =>
      _localizedStrings['readFileError'] ??
      'Datei konnte nicht gelesen werden: {error}';
  String get invalidJson =>
      _localizedStrings['invalidJson'] ?? 'Ungültiges JSON-Dokument';
  String get import => _localizedStrings['import'] ?? 'Importieren';
  String get valueDialogTitle =>
      _localizedStrings['valueDialogTitle'] ?? 'Wert für {slotLabel} eingeben';
  String get valueHint =>
      _localizedStrings['valueHint'] ?? 'Zahl zwischen 80 und 110';
  String get valueError =>
      _localizedStrings['valueError'] ??
      'Bitte eine Zahl zwischen 80 und 110 eingeben';
  String get draconicAspectTitle =>
      _localizedStrings['draconicAspectTitle'] ?? 'Draconic Aspect {aspect}';
  String get draconicAspectButton =>
      _localizedStrings['draconicAspectButton'] ?? 'Draconic Aspect I';
  String get draconicItemDialogTitle =>
      _localizedStrings['draconicItemDialogTitle'] ??
      'Draconic Item für {slotLabel}';
  String get draconicItemLabel =>
      _localizedStrings['draconicItemLabel'] ?? 'Draconic Item';
  String get draconicLevelLabel =>
      _localizedStrings['draconicLevelLabel'] ?? 'Level (z. B. 159 oder 161)';
  String get draconicLevelError =>
      _localizedStrings['draconicLevelError'] ??
      'Bitte ein gültiges Level eingeben';
  String get back => _localizedStrings['back'] ?? 'Zurück';

  String translate(String key, {Map<String, String>? params}) {
    String value = _localizedStrings[key] ?? key;
    if (params != null) {
      for (final entry in params.entries) {
        value = value.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return value;
  }

  Future<bool> load() async {
    final String json = await rootBundle.loadString('lib/l10n/app_de.arb');
    final Map<String, dynamic> data =
        const JsonDecoder().convert(json) as Map<String, dynamic>;
    _localizedStrings = data.map(
      (String key, dynamic value) =>
          MapEntry<String, String>(key, value.toString()),
    );
    return true;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'de';

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
