// Fixed addresses and links of the app.
// The web version reads them from the .env file, the mobile apps have their own file.
export 'package:app/config/app_config_mobile.dart'
    if (dart.library.js_interop) 'package:app/config/app_config_web.dart';
