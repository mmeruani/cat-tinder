import 'package:flutter/widgets.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'data/the_cat_api_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    CatTinderApp(
      repository: TheCatApiRepository(
        baseUrl: AppConfig.baseUrl,
        apiKey: AppConfig.apiKey,
      ),
    ),
  );
}
