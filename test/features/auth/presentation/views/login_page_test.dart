import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/auth/presentation/views/login_page.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

// class FakeAuthEvent extends Fake implements AuthEvent {}

// class FakeAuthState extends Fake implements AuthState {}

void main() {
  // setUpAll(() {
  //   registerFallbackValue(FakeAuthEvent());
  //   registerFallbackValue(FakeAuthState());
  // });

  late MockAuthBloc mockAuthBloc;

  setUp(() {
    getIt.reset();
    mockAuthBloc = MockAuthBloc();
    getIt.registerFactory<AuthBloc>(() => mockAuthBloc);
    when(() => mockAuthBloc.state).thenReturn(const AuthInitialState());
    whenListen<AuthState>(mockAuthBloc, const Stream<AuthState>.empty());
  });

  tearDown(() async {
    await mockAuthBloc.close();
    getIt.reset();
  });

  testWidgets('enter input and tap login button', (tester) async {
    bool isLoginPressed = false;

    await tester.pumpWidget(MaterialApp(home: const LoginPage()));

    await tester.enterText(
      find.byKey(LoginPage.phoneNumTextFieldKey),
      '0587883055',
    );
    await tester.enterText(
      find.byKey(LoginPage.passwordTextFieldKey),
      '12345678',
    );
    await tester.tap(find.byKey(LoginPage.loginButtonKey));
    await tester.pump();

    verify(
      () => mockAuthBloc.add(
        any(
          that: predicate<LoginEvent>(
            (e) => e.userLogin == '0587883055' && e.password == '12345678',
          ),
        ),
      ),
    ).called(1);
  });
}
