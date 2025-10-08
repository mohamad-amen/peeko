import 'package:device_info_plus/device_info_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peeko/core/services/api_service.dart';
import 'package:peeko/core/services/local_storage_service.dart';
import 'package:peeko/features/auth/services/auth_service.dart';
import 'package:peeko/features/auth/services/device_info_service.dart';
import 'package:peeko/features/profile/repositories/profilel_repository.dart';
import 'package:peeko/features/videos/services/media_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

GetIt getIt = GetIt.instance;

Future<void> setupGetIt() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // Services //
  getIt.registerSingleton<AuthService>(AuthService(prefs));
  getIt.registerSingleton<LocalStorageService>(LocalStorageService(prefs));
  getIt.registerSingleton<DeviceInfoService>(DeviceInfoService(DeviceInfoPlugin()));
  getIt.registerSingleton<MediaService>(MediaService(ImagePicker()));
  getIt.registerSingleton<APIService>(APIService());

  // Repositories //
  getIt.registerSingleton<ProfileRepository>(ProfileRepository(getIt<APIService>()));
}
