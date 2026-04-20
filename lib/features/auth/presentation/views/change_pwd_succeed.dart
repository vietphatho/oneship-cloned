import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_button.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';

class ChangePwdSucceed extends StatelessWidget {
  const ChangePwdSucceed({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Container(
          padding: AppDimensions.mediumPaddingAll,
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.green100,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Icon(
                        Icons.check,
                        color: AppColors.green600,
                        size: 20,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const CustomText(
                      text: "Thay đổi mật khẩu thành công",
                      bold: true,
                    ),
                    const SizedBox(height: 10),
                    const CustomText(
                      textAlign: TextAlign.center,
                      text:
                          "Mật khẩu mới của bạn đã được cập nhật. Hãy sử dụng mật khẩu này để đăng nhập lần tiếp theo",
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  CustomButton(
                    onPressed: () {
                      Navigator.popUntil(
                        context,
                        (route) => route.settings.name == PathRoutes.loginPage,
                      );
                    },
                    label: "Đăng nhập ngay",
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () {},
                    child: Container(
                      height: 55,
                      width: AppDimensions.getSize(context).width,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.grey100),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const CustomText(
                        text: "Về trang chủ",
                        color: Colors.black,
                        bold: true,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
