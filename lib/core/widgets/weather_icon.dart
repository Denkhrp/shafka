import 'package:flutter/material.dart';

import '../../data/models/weather.dart';

/// Іконка стану неба для картки погоди.
IconData skyIcon(SkyCondition sky) => switch (sky) {
      SkyCondition.clear => Icons.wb_sunny,
      SkyCondition.partlyCloudy => Icons.wb_cloudy,
      SkyCondition.cloudy => Icons.cloud,
      SkyCondition.rain => Icons.water_drop,
      SkyCondition.snow => Icons.ac_unit,
    };
