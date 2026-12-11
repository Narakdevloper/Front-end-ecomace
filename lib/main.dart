import 'package:ecomace_app/core/network/api_client.dart';
import 'package:ecomace_app/app/app_providers.dart';
import 'package:ecomace_app/app/ecomace_app.dart';
import 'package:flutter/widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(withAppProviders(apiClient: ApiClient(), child: const EcomaceApp()));
}
