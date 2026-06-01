import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_date_time_picker.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_header.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_session.dart';
import 'package:path_provider/path_provider.dart';

class ProfileManagementPage extends StatefulWidget {
  const ProfileManagementPage({super.key});

  @override
  State<ProfileManagementPage> createState() => _ProfileManagementPageState();
}

class _ProfileManagementPageState extends State<ProfileManagementPage> {
  late ProfileManagementBloc _profileManagementBloc;
  final UserManager _user = getIt.get();

  @override
  void initState() {
    super.initState();
    _profileManagementBloc = getIt.get();
    _profileManagementBloc.init();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      safeBottom: false,
      appBarTitle: "profile_management_title".tr(),
      isBack: false,
      padding: AppDimensions.mediumPaddingHorizontal,
      child: BlocBuilder<ProfileManagementBloc, ProfileManagementState>(
        bloc: _profileManagementBloc,
        buildWhen: (_, state) => state is ProfileManagementInittedState,
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSpacing.vertical(AppDimensions.largeSpacing),
                const Hero(
                  tag: Constant.profileAvatarHeroKey,
                  child: CustomAvatar(
                    size: AppDimensions.defaultAvatarRadius * 1.8,
                  ),
                ),
                AppSpacing.vertical(AppDimensions.smallSpacing),
                CustomText(
                  text:
                      "${"hello".tr()} ${FunctionUtils.formatLastName(_user.currentUser?.userNicename) ?? _user.currentUser?.userLogin}",
                  textStyle: AppTextStyles.titleMedium,
                  bold: true,
                  color: AppTheme.getColorScheme(context).onSurface,
                ),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                const ProfileManagementHeader(),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                ..._profileManagementBloc.profileManagementModules.map(
                  (module) => Column(
                    children: [
                      ProfileManagementSession(module: module),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                    ],
                  ),
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                CustomButton.secondaryButton(
                  label: 'Open Logger Page',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const _AppLoggerPage(),
                      ),
                    );
                  },
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                const _LogOutButton(),
                AppSpacing.vertical(AppDimensions.largeSpacing),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AppLoggerPage extends StatefulWidget {
  const _AppLoggerPage();

  @override
  State<_AppLoggerPage> createState() => _AppLoggerPageState();
}

class _AppLoggerPageState extends State<_AppLoggerPage> {
  late DateTime currentDate;

  StreamController<List<String>>? _logController;
  StreamSubscription<FileSystemEvent>? _fileSub;

  @override
  void initState() {
    currentDate = DateTime.now();
    _logController = StreamController<List<String>>();

    _startTrackingLog();
    super.initState();
  }

  @override
  void dispose() {
    _logController?.close();
    _fileSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: 'Logger Page',
      child: Padding(
        padding: AppDimensions.mediumPaddingAll,
        child: Column(
          children: [
            CustomDateTimePicker(
              initialDateTime: currentDate,
              initValue: DateFormat(
                Constant.defaultDateFormat,
              ).format(currentDate),
              onChanged: (value) {
                var selectedDate = DateFormat(
                  Constant.defaultDateFormat,
                ).parse(value);
                setState(() {
                  currentDate = selectedDate;
                });
              },
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<String>>(
              stream: _logController?.stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final log = snapshot.data ?? [];

                return Expanded(
                  child: ListView.separated(
                    itemCount: log.length,
                    itemBuilder: (context, index) {
                      return SelectableText(
                        log[index],
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 16);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _startTrackingLog() async {
    final file = await _getLogFile();

    if (!await file.exists()) {
      await file.create(recursive: true);
    }

    // load lần đầu
    _emitLatestLog(file);

    // listen realtime
    // file.watch(events: FileSystemEvent.modify).listen((_) {
    //   _emitLatestLog(file);
    // });
    _fileSub = file.watch(events: FileSystemEvent.modify).listen((_) {
      _emitLatestLog(file);
    });
  }

  Future<void> _emitLatestLog(File file) async {
    try {
      final content = await file.readAsLines();
      if (_logController?.isClosed ?? true) return;
      _logController?.add(content.reversed.toList());

      await Future.delayed(const Duration(milliseconds: 50));
    } catch (e) {
      if (_logController?.isClosed ?? true) return;
      _logController?.add(['Read log error: $e']);
    }
  }

  Future<File> _getLogFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = _logFileNameByDate(currentDate);
    return File('${dir.path}/$fileName');
  }

  String _logFileNameByDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return 'app_log_$y-$m-$d.txt';
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton();

  @override
  Widget build(BuildContext context) {
    final AuthBloc authBloc = getIt.get();

    return BlocListener(
      bloc: authBloc,
      listenWhen: (previous, current) => current is AuthLogOutState,
      listener: _handleListener,
      child: CustomButton.primaryButton(
        label: "log_out".tr(),
        onPressed: () {
          CustomDialog.showQuestionDialog(
            context,
            message: "log_out_confirm".tr(),
            title: "log_out",
            onPositiveTapped: authBloc.logOut,
          );
        },
      ),
    );
  }

  void _handleListener(BuildContext context, AuthState state) {
    if (state is AuthLogOutState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          FunctionUtils.handleAfterLogOut();
          CustomDialog.hideLoadingDialog(context);
          Navigator.pushNamedAndRemoveUntil(
            context,
            PathRoutes.loginPage,
            (_) => false,
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}
