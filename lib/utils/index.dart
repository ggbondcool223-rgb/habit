import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void successToast(String msg) {
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.green,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

void errorToast(String msg) {
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.red,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

String getDateString(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String extractDateFromDateTime(String dateTimeString) {
  if (dateTimeString.contains(' ')) {
    return dateTimeString.split(' ')[0];
  }
  return dateTimeString;
}

final Map<String, IconData> habitIconMap = {
  'coffee': Icons.coffee,
  'book': Icons.book,
  'directions_run': Icons.directions_run,
  'self_improvement': Icons.self_improvement,
  'fitness_center': Icons.fitness_center,
  'track_changes': Icons.track_changes,
  'edit': Icons.edit,
  'palette': Icons.palette,
  'music_note': Icons.music_note,
  'sports_esports': Icons.sports_esports,
  'article': Icons.article,
  'lightbulb': Icons.lightbulb,
  'local_fire_department': Icons.local_fire_department,
  'star': Icons.star,
  'auto_awesome': Icons.auto_awesome,
  'school': Icons.school,
  'work': Icons.work,
  'emoji_events': Icons.emoji_events,
  'redeem': Icons.redeem,
  'wb_sunny': Icons.wb_sunny,
  'nightlight': Icons.nightlight,
  'restaurant': Icons.restaurant,
  'local_cafe': Icons.local_cafe,
  'shopping_cart': Icons.shopping_cart,
  'home': Icons.home,
  'flight': Icons.flight,
  'directions_bike': Icons.directions_bike,
  'directions_walk': Icons.directions_walk,
  'local_hospital': Icons.local_hospital,
  'spa': Icons.spa,
  'volunteer_activism': Icons.volunteer_activism,
  'eco': Icons.eco,
  'pets': Icons.pets,
  'camera_alt': Icons.camera_alt,
  'beach_access': Icons.beach_access,
  'pool': Icons.pool,
  'kitchen': Icons.kitchen,
  'cleaning_services': Icons.cleaning_services,
  'water_drop': Icons.water_drop,
  'local_drink': Icons.local_drink,
  'fastfood': Icons.fastfood,
  'lunch_dining': Icons.lunch_dining,
  'breakfast_dining': Icons.breakfast_dining,
  'dinner_dining': Icons.dinner_dining,
  'bedtime': Icons.bedtime,
  'alarm': Icons.alarm,
  'timer': Icons.timer,
  'watch_later': Icons.watch_later,
  'psychology': Icons.psychology,
  'mood': Icons.mood,
  'sentiment_satisfied': Icons.sentiment_satisfied,
  'emoji_emotions': Icons.emoji_emotions,
  'celebration': Icons.celebration,
  'extension': Icons.extension,
  'games': Icons.games,
  'theaters': Icons.theaters,
  'movie': Icons.movie,
  'headphones': Icons.headphones,
  'speaker': Icons.speaker,
  'brush': Icons.brush,
  'draw': Icons.draw,
  'sports_soccer': Icons.sports_soccer,
  'sports_basketball': Icons.sports_basketball,
  'sports_tennis': Icons.sports_tennis,
  'sports_baseball': Icons.sports_baseball,
};

IconData getHabitIcon(String iconName) {
  
  if (habitIconMap.containsKey(iconName)) {
    return habitIconMap[iconName]!;
  }
  
  return Icons.check_circle_outline;
}
