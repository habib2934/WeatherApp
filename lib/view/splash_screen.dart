import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weather_app_getx/utils/colors.dart';
import 'package:weather_app_getx/view/home_screen.dart';

class SplashScreen extends StatefulWidget{
  const SplashScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return SplashScreenState();
  }




}

class SplashScreenState extends State<SplashScreen>{
  late Timer _timer;

  @override
  void initState(){
    _timer = Timer(Duration(seconds: 3),() {

      if(mounted){
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (context) => WeatherAppScreen())
        );
      }

    });

    super.initState();


  }

  @override
  void dispose(){
    _timer.cancel();
    super.dispose();


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
          child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
            child: Column(
              children: [
                Center(child: Text('Weather in your city',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.5,
                    height: 1.2,
                    color: Theme.of(context).colorScheme.secondary
                  ),
                ),


                ),

                Spacer(),
                Image.asset("assets/images/weather.png",height: 350,),
                Spacer(),

                Center(child: Text('Get to know your \nUpdate weather forcast',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.5,
                      height: 1.2,
                      color: Colors.white
                  ),
                ),


                ),

                Padding(
                    padding: EdgeInsets .symmetric(
                      horizontal: 50,
                      vertical: 15
                    ),

               child: ElevatedButton(onPressed: (){

                 _timer.cancel();
                 Navigator.pushReplacement(context,
                     MaterialPageRoute(builder: (context) => WeatherAppScreen())
                 );



               },
                   style: ElevatedButton.styleFrom(
                     shape: RoundedRectangleBorder(
                       borderRadius: BorderRadius.circular(15),
                     ),
                     backgroundColor: buttonColor
                   ),
                   child: Padding(
                     padding: const EdgeInsets.all(15),
                     child: Text('Get started',style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                       color: Colors.white
                     ),
                     ),
                   )
               ),

                )




              ],
            ),

          )
      ),

    );
  }

}