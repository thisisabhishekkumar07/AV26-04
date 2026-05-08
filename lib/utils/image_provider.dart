export 'image_provider_stub.dart'
  if (dart.library.html) 'image_provider_web.dart'
  if (dart.library.io) 'image_provider_mobile.dart';
