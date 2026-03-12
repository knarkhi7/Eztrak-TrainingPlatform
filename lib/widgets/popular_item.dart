import 'package:flutter/material.dart';
import 'package:eztrak_training_platform/theme/color.dart';


class PopularItem extends StatelessWidget {
  PopularItem({Key? key, required this.data}) : super(key: key);
  final data;

  @override
  Widget build(BuildContext context) {
    return Container(

      child: Column(
        children: [
          Expanded(
            child: _buildItemImage(),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color:primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
            ),
            child: Center(
              child: Text(
                data["name"],
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  _buildItemImage() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(15),
          topRight: Radius.circular(15),
        ),
        image: DecorationImage(
          fit: BoxFit.cover,
          image: NetworkImage(data["image"]),
        ),
      ),
    );
  }
}
