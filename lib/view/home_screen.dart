import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:weather_app_getx/api/api.dart';
import 'package:weather_app_getx/view/weekly_forecast.dart';

import '../provider/theme_provider.dart';

class WeatherAppScreen extends ConsumerStatefulWidget{
  const WeatherAppScreen({super.key});

  @override
  ConsumerState<WeatherAppScreen> createState() => _WeatherAppScreenState();
}

class _WeatherAppScreenState extends ConsumerState<WeatherAppScreen> {

  final weatherService = WeatherApiService();

  String city = "Dhaka, Bangladesh";
  String country = '';
  Map<String, dynamic> currentValue = {};
  List<dynamic> hourly = [];
  List<dynamic> pastWeek = [];
  List<dynamic> nextSevenDays = [];
  bool isLoading = false;

  @override
  void initState(){
    super.initState();
  fetchWeather();

  }

  Future<void> fetchWeather() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Fetch both current + forecast data and past 7 days data
      final forecast = await weatherService.getHourlyForecast(city);
      final past = await weatherService.getPastSevenDaysWeather(city);

      setState(() {
        // Current weather
        currentValue = forecast['current'] ?? {};

        // Hourly forecast for today
        hourly = forecast['forecast']?['forecastday']?[0]?['hour'] ?? [];

        // Next 7 days forecast
        nextSevenDays = forecast['forecast']?['forecastday'] ?? [];

        // Past week’s weather (from history API)
        pastWeek = past;

        // Country name from location object
        country = forecast['location']?['country'] ?? '';

        isLoading = false;
      });
    } catch (e) {
      setState(() {
        currentValue = {};
        hourly = [];
        pastWeek = [];
        nextSevenDays = [];
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("City not found. Please enter a valid city."),
        ),
      );
    }
  }

  String formateTime(String timeString){
    DateTime time = DateTime.parse(timeString);
    return DateFormat.j().format(time);

  }





  @override
  Widget build(BuildContext context) {


    String getMaxTemp(List<dynamic> hourly) {
      print("🔍 Hourly data: $hourly");
      if (hourly.isEmpty) return "N/A";

      try {
        final temps = hourly
            .map((h) => (h['temp_c'] as num).toDouble()) // safely convert
            .toList();

        final maxTemp = temps.reduce((a, b) => a > b ? a : b);
        return "${maxTemp.toStringAsFixed(1)}°C";
      } catch (e) {
        debugPrint("Error finding max temp: $e");
        return "N/A";
      }
    }



    final themeMode = ref.watch(themeNotifierProvider);
    final notifier = ref.watch(themeNotifierProvider.notifier);
    final isDark = themeMode == ThemeMode.dark;

    String iconPath = currentValue['condition'] ? ['icon']?? '';
    String imageUrl = iconPath.isNotEmpty ? "https:$iconPath" : '';
   
    Widget imageWidgets = imageUrl.isNotEmpty ? Image.network(imageUrl, height: 200, width: 200, fit: BoxFit.cover,): SizedBox();

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          SizedBox(width: 20,),
          SizedBox(width: 320,
            height: 50,
            child: TextField(
              style: TextStyle(
                color: Theme.of(context).colorScheme.secondary
              ),
              onSubmitted: (value){
                if(value.trim().isEmpty){

                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Please enter valid city.")
                      )
                  );

                  return;
                }
                city = value.trim();
                fetchWeather();

              },
              decoration: InputDecoration(
                  labelText: "Search city",
                  prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.surface,),
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.surface),

                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.surface
                      )
                  ),

                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.surface
                      )
                  )

              ),
            ),
          ),
          Spacer(),

          GestureDetector(
            onTap: notifier.toggleTheme,
            child: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode ,
                color: isDark ? Colors.black : Colors.white,
              size: 30,
            ),

          ),

          SizedBox(width: 25,)

        ],

      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 20,),

            if(isLoading) const Center(child: CircularProgressIndicator(),)

            else...[
              if(currentValue.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "$city${country.isNotEmpty ? ', $country' : ''}",
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.secondary

                      ),
                    ),
                    Text('${currentValue['temp_c']}°C',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.secondary

                    ),
                    ),

                    Text('${currentValue['condition']['text']}',
                      style: TextStyle(
                       fontSize: 22,
                          color: Theme.of(context).colorScheme.secondary
                      ) ,

                    ),
                    SizedBox(height: 10,),
                    imageWidgets,

                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary,
                              offset: const Offset(1, 1),
                              blurRadius: 10,
                              spreadRadius: 1,
                            )
                          ],
                          borderRadius: BorderRadius.circular(30),
                        ),

                        // ✅ FIXED: Removed the outer Flexible
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            // 🌧 Humidity
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.network(
                                  "https://cdn-icons-png.flaticon.com/256/4148/4148460.png",
                                  width: 30,
                                  height: 30,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "${currentValue['humidity']}%",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Humidity",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                  ),
                                ),
                              ],
                            ),

                            // 🌬 Wind
                            Flexible(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset("assets/images/windmill.png", width: 30, height: 30),
                                  const SizedBox(height: 5),
                                  Text(
                                    "${currentValue['wind_kph']} kph",
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    "Wind",
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // 🌡 Max Temp
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.network(
                                  "https://cdn-icons-png.flaticon.com/512/1850/1850753.png",
                                  width: 30,
                                  height: 30,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  getMaxTemp(hourly),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Max Temp",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 15,),

                    Container(
                      height: 200,
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Theme.of(context).colorScheme.secondary
                          ),
                        ),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(40)
                        )
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(height: 10,),
                            Padding(
                                padding:EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10
                                ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Today's Forecast",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w400,
                                      color: Theme.of(context).colorScheme.secondary
                                    ),
                                  ),

                                  GestureDetector(onTap: (){
                                    Navigator.push(context,
                                        MaterialPageRoute(
                                            builder:
                                                (context)=>
                                                    WeeklyForecast(city: city,
                                                        currentValue: currentValue,
                                                        pastWeek: pastWeek,
                                                        nextSevenDay: nextSevenDays)
                                        ));


                                  },
                                  child: Text("Weekly Forecast",
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                        color: Theme.of(context).colorScheme.secondary
                                    ),

                                  ),
                                  )

                                ],
                              ),
                            ),

                            Divider(color:  Theme.of(context).colorScheme.secondary,),
                            SizedBox(height: 10,),

                            SizedBox(
                              height: 165,
                              child: ListView.builder(
                                 scrollDirection: Axis.horizontal,
                                  itemCount: hourly.length,
                                  itemBuilder: (context, index){
                                    final hour = hourly[index];
                                    final now = DateTime.now();
                                    final hourTime = DateTime.parse(hour['time']);
                                    final isCurrentHour = now.hour == hourTime.hour &&
                                    now.day == hourTime.day;

                                    return Padding(
                                        padding: EdgeInsets.all(8),
                                      child: Container(
                                        height: 70,
                                        padding: EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: isCurrentHour ? Colors.orangeAccent : Colors.black38,
                                          borderRadius: BorderRadius.circular(40)
                                        ),

                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(isCurrentHour
                                                ? "Now"
                                                : formateTime(hour['time']),
                                              style: TextStyle(
                                                color: Theme.of(context).colorScheme.secondary,
                                                fontWeight: FontWeight.w500
                                              ),
                                            ),
                                            SizedBox(height: 10,),

                                            Image.network(
                                              "https:${hour['condition']['icon']}",
                                              width: 50,
                                              height: 50,
                                              fit: BoxFit.cover,
                                            ),


                                            SizedBox(height: 10,),

                                            Text("${hour['temp_c']} °C",
                                            style: TextStyle(
                                            color: Theme.of(context).colorScheme.secondary,
                                              fontWeight: FontWeight.w600
                                            ),
                                            )


                                          ],
                                        ),
                                      ),



                                    );

                                  }
                              ),
                            )

                          ],
                        ),
                      ),


                    )

                  ],
                )

            ]
          ],
        ),
      ),


    );
  }
}