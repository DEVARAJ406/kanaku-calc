import 'package:flutter/material.dart';
import 'app/app.dart';
import 'data/database/db_helper.dart';
import 'data/repositories/settings_repository.dart';
import 'services/ads_service/ad_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdService.instance.init();

  final settings = await SettingsRepository.instance.load();
  final favorites = await DbHelper.instance.getFavoriteIds();

  runApp(
    KanakuCalcApp(
      initialSettings: settings,
      initialFavorites: favorites,
    ),
  );
}
