import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:make_choice/routes/routes.dart';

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
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 22),
          child: InkWell(
            onTap: () {
              Get.toNamed(Routes.dashboard);
            },
            child: Transform.translate(
              offset: Offset(0, 2),
              child: Opacity(
                opacity: 0.7,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.home_outlined,
                      size: 25,
                      color: Colors.deepOrange,
                    ),
                    Transform.translate(
                      offset: Offset(0, -4),
                      child: Text(
                        'Home',
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontSize: 12,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        )
      ],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);
}
