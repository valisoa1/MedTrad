import 'package:flutter/material.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      //color: const Color.fromARGB(14, 148, 130, 130),
      child: Stack(
        children: [
          TextField(
            decoration: InputDecoration(
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  width: 0,
                  style: BorderStyle.none,
                ),
              ), 
              prefixIcon: Icon(
                Icons.search_outlined,
                size: 30,
              ),
              hintText: 'recherche',
              hintStyle: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              )
            ),
          ),
          Positioned(
            right: 12,
            bottom: 55,
            child: Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color.fromARGB(255, 205, 200, 200), 
              ),
              child: Icon(
                Icons.mic_outlined,
                color: const Color.fromARGB(255, 44, 39, 39),
                size: 25,
              ),
            ),
          )
        ],
      ),
    );
  }
}