import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/features/user/data/models/response/get_user_documents_response.dart';
import 'package:oneship_mobile/features/user/data/repository/user_repository.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_state.dart';

@lazySingleton
class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _userRepository;

  UserDocument? _nationalCard;
  UserDocument? get nationalCard => _nationalCard;

  UserDocument? _drivingLicense;
  UserDocument? get drivingLicense => _drivingLicense;

  UserBloc(this._userRepository)
    : super(UserRegistrationInitState(Resource.loading())) {
    on<GetUserInfoEvent>(_getUserInfo);
    on<UserGetDocumentsEvent>(_onGetUserDocumentsEvent);
  }
  Future<void> _getUserInfo(GetUserInfoEvent event, Emitter emit) async {
    emit(GetUserInfoState(Resource.loading()));
    final response = await _userRepository.getUserInfo();
    emit(GetUserInfoState(response));
  }

  FutureOr<void> _onGetUserDocumentsEvent(
    UserGetDocumentsEvent event,
    Emitter<UserState> emit,
  ) async {
    emit(UserGetDocumentsState(Resource.loading()));

    final getNationalInfoRes = _userRepository.getUserDocuments(
      documentType: DocumentType.NATIONAL_ID,
    );
    final getDrivingLicenseInfoRes = _userRepository.getUserDocuments(
      documentType: DocumentType.DRIVING_LICENSE,
    );

    var result = await Future.wait([
      getNationalInfoRes,
      getDrivingLicenseInfoRes,
    ]);

    _nationalCard = result.first.data?.data?.firstOrNull;
    _drivingLicense = result.last.data?.data?.firstOrNull;

    emit(UserGetDocumentsState(Resource.success(null)));
  }
  //

  Future<void> fetchUserInfo() async {
    add(const GetUserInfoEvent());
    await Future.delayed(const Duration(seconds: 2), () {
      add(const UserGetDocumentsEvent());
    });
  }
}
