import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/features/profile_management/data/models/notification_setting_group.dart';
import 'package:oneship_mobile/features/profile_management/data/models/notification_setting_type.dart';
import 'package:oneship_mobile/features/profile_management/data/models/profile_management_module.dart';
import 'package:oneship_mobile/features/profile_management/data/models/profile_security_module.dart';
import 'package:oneship_mobile/features/profile_management/data/models/questions_module.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_event.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_state.dart';

@lazySingleton
class ProfileManagementBloc
    extends Bloc<ProfileManagementEvent, ProfileManagementState> {
  ProfileManagementBloc()
    : super(ProfileManagementInittedState(Resource.loading())) {
    on<ProfileManagementInitEvent>(_onInitData);
  }

  List<ProfileManagementModule> _profileManagementModules = [];
  List<ProfileManagementModule> get profileManagementModules =>
      _profileManagementModules;

  List<NotificationSettingType> _notificationSettings = [];
  List<NotificationSettingType> get notificationSettings =>
      _notificationSettings;

  List<NotificationSettingGroup> _notificationSettingGroup = [];
  List<NotificationSettingGroup> get notificationSettingGroup =>
      _notificationSettingGroup;

  List<ProfileSecurityModule> _profileSecurityModules = [];
  List<ProfileSecurityModule> get profileSecurityModules =>
      _profileSecurityModules;

  List<QuestionsModule> _questionsModule = [];
  List<QuestionsModule> get questionsModule => _questionsModule;

  final bool _isEnableNotification = true;
  bool get isEnableNotification => _isEnableNotification;

  void _onInitData(
    ProfileManagementInitEvent event,
    Emitter<ProfileManagementState> emit,
  ) async {
    final String response = await rootBundle.loadString(
      'assets/json/profile_management_modules.json',
    );

    var rawData = jsonDecode(response)["data"] as List;
    _profileManagementModules =
        rawData.map((e) => ProfileManagementModule.fromJson(e)).toList();
    emit(ProfileManagementInittedState(Resource.success(true)));

    // Notification Settings
    final String notificationResponse = await rootBundle.loadString(
      'assets/json/notification_setting_type.json',
    );
    var notificationRawData = jsonDecode(notificationResponse)["data"] as List;
    _notificationSettings =
        notificationRawData
            .map((e) => NotificationSettingType.fromJson(e))
            .toList();

    // Notification Setting Group
    final String notificationGroupResponse = await rootBundle.loadString(
      'assets/json/notification_setting_group.json',
    );
    var notificationDetailRawData =
        jsonDecode(notificationGroupResponse)["data"] as List;
    _notificationSettingGroup =
        notificationDetailRawData
            .map((e) => NotificationSettingGroup.fromJson(e))
            .toList();

    // Profile Security Modules
    final String profileSecurityResponse = await rootBundle.loadString(
      'assets/json/profile_security_module.json',
    );
    var profileSecurityRawData =
        jsonDecode(profileSecurityResponse)["data"] as List;
    _profileSecurityModules =
        profileSecurityRawData
            .map((e) => ProfileSecurityModule.fromJson(e))
            .toList();

    // Questions Module
    final String questionsResponse = await rootBundle.loadString(
      'assets/json/questions.json',
    );
    var questionsRawData = jsonDecode(questionsResponse)["data"] as List;
    _questionsModule =
        questionsRawData.map((e) => QuestionsModule.fromJson(e)).toList();
  }

  void init() {
    add(const ProfileManagementInitEvent());
  }
}
