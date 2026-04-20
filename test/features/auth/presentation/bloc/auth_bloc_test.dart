import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/features/auth/data/repository/auth_repository.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';

import '../../data/repository/auth_repository_test.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  late AuthBloc bloc;

  setUpAll(() {
    registerFallbackValue(FakeLoginRequest());
  });

  setUp(() {
    repo = MockAuthRepository();
    bloc = AuthBloc(repo);
  });

  tearDown(() {
    bloc.close();
  });

  blocTest<AuthBloc, AuthState>(
    'emits loading then success when login succeeds',
    build: () {
      // stub repo.login to return Resource.success(...) with proper payload
      when(() => repo.login(any())).thenAnswer((_) async => Resource.loading());
      return bloc;
    },
    act: (b) => b.add(LoginEvent('0587883055', '12345678')),
    expect:
        () => [
          isA<AuthLoginState>().having(
            (s) => s.resourceLogin.state,
            'loading',
            Result.loading,
          ),
          isA<AuthLoginState>().having(
            (s) => s.resourceLogin.state,
            'success',
            Result.success,
          ),
        ],
  );
}
