import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'user/user_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/home';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(child: UserWidget()),
    );
  }
}
