import 'package:flutter/material.dart';
import 'package:peeko/core/service_locator.dart';
import 'package:peeko/features/profile/models/user_model.dart';
import 'package:peeko/features/profile/repositories/profilel_repository.dart';

class ProfileProvider extends ChangeNotifier {
  UserModel? user;
  final ProfileRepository _profileRepository = getIt<ProfileRepository>();

  void fetchUserData(String username) async {
    user = await _profileRepository.fetchUserData(username);
    notifyListeners();
  }
}
