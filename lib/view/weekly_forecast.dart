import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WeeklyForecast extends StatefulWidget{
  final Map<String, dynamic> currentValue;
  final String city;
  final List<dynamic> pastWeek;
  final List<dynamic> nextSevenDay;

  const WeeklyForecast({super.key,
    required this.city,
    required this.currentValue,
    required this.pastWeek,
    required this.nextSevenDay,
  });

  @override
  State<StatefulWidget> createState() {
    return WeeklyForecastState();
  }

}

class WeeklyForecastState extends State<WeeklyForecast>{
  String formateApiData(String dataString){
    DateTime date = DateTime.parse(dataString);
    return DateFormat('d MMMM, EEEE').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: SafeArea(
          child:SingleChildScrollView(
           padding: EdgeInsets.all(8),
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.center,
             children: [
               Column(
                 children: [
                   Text(
                     widget.city,
                     maxLines: 1,
                     textAlign: TextAlign.center,
                     overflow: TextOverflow.ellipsis,
                     style: TextStyle(
                         fontSize: 40,
                         fontWeight: FontWeight.w400,
                         color: Theme.of(context).colorScheme.secondary

                     ),
                   ),
                   Text('${widget.currentValue['temp_c']}°C',
                     style: TextStyle(
                         fontSize: 30,
                         fontWeight: FontWeight.w500,
                         color: Theme.of(context).colorScheme.secondary

                     ),
                   ),

                   Text('${widget.currentValue['condition']['text']}',
                     style: TextStyle(
                         fontSize: 22,
                         color: Theme.of(context).colorScheme.secondary
                     ) ,

                   ),
                   Image.network("https:${widget.currentValue['condition']['icon'] ?? ''}",
                     width: 150,
                     height: 150,
                     fit: BoxFit.cover,
                   )

                 ],
               ),

               // next 7 days forecast
               SizedBox(height: 20,),
               Text('Next 7 days forecast',
                 style: TextStyle(
                   fontSize: 18,
                   fontWeight: FontWeight.bold,
                   color:  Theme.of(context).colorScheme.secondary

                 ),
               ),

               SizedBox(height: 10,),

               ...widget.nextSevenDay.map((day){
                 final data = day['date'] ?? "";
                 final condition = day['day'] ? ['condition'] ? ['text'] ?? '';
                 final icon = day['day'] ? ['condition'] ? ['icon'] ?? '';
                 final maxTemp =  day['day'] ? ['maxtemp_c'] ?? '';
                 final minTemp =  day['day'] ? ['mintemp_c'] ?? '';

                 return ListTile(
                   leading: Image.network('https:$icon'),
                   title: Text(formateApiData(data),
                   style: TextStyle(
                     color:  Theme.of(context).colorScheme.secondary
                   ),
                   ),

                   subtitle: Text("$condition $minTemp - $maxTemp °C",
                     style: TextStyle(
                         color:  Theme.of(context).colorScheme.secondary
                     ),
                   ),
                 );


               })



             ],
           ),
          )

      ),


    );
  }

}