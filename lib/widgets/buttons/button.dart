import 'package:canteenapp/utils/colors_app.dart';
import 'package:flutter/material.dart';

class ButtonT1 extends StatelessWidget {
  final String title;
  final Null Function()? onPressed;

  const ButtonT1({super.key, required this.title, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        // border: Border.all(color: Color(0xFF393D48), width: 1),
      ),
      child: Material(
        color: AppColors.button, // or any color you want
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onPressed,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Color(0xFF393D48), width: 0.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontVariations: const <FontVariation>[
                      FontVariation('wght', 500),
                    ],
                    color: AppColors.cardText,
                    fontFamily: 'Satoshi',
                  ),
                ),
                Image.asset('assets/icons/icons8-right-arrow-50.png', width: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
