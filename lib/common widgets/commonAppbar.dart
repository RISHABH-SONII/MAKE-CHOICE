import 'package:flutter/material.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final double toolbarHeight;
  final Color backgroundColor;

  CommonAppBar({
    Key? key,
    this.toolbarHeight = 80.0,
    this.backgroundColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: toolbarHeight,
      backgroundColor: backgroundColor,
      centerTitle: true,
      title: Image.asset(
        'assets/images/main_logo.jpg',
        color: Colors.deepOrange,
        fit: BoxFit.fill,
        width: 180,
      ),
      /* actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18.0),
          child: GestureDetector(
            onTap: () {
              Get.toNamed(Routes.profile); // Navigate to the profile screen when tapped
            },
            child: CircleAvatar(
              radius: 16,
              child: Image.asset("assets/images/main_logo.jpg"),
              // backgroundImage: profileController.profileImageUrl.isNotEmpty
              //     ? NetworkImage(profileController.profileImageUrl.value)
              //     : AssetImage('assets/images/default_profile.png') as ImageProvider,
            ),
          ),
        ),
      ],*/
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);
}
