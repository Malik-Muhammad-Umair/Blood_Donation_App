
import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class practice  extends StatefulWidget {
  const practice({super.key});


  @override
  State<practice> createState() => practicestate();
}

class practicestate extends State<practice> {
  getcurrentlocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      log("Denied");
      permission = await Geolocator.requestPermission();
    }
    else{
      Position curentpsoition=await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      log("latitude =${curentpsoition.latitude.toString()}");
      log("longitude =${curentpsoition.longitude.toString()}");
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("practice"),
        backgroundColor: Color(0xFFC62828),
        foregroundColor: Colors.white,
        centerTitle: true,
    ),
          body: Center(
        child: ElevatedButton(onPressed: (){
          getcurrentlocation();
        }, child: Text("Grap location")),
    ),
    );

  }
}
