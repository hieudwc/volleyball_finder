import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Icon dùng trong app (Figma › 🧩 Components › Icons).
///
/// Ưu tiên CupertinoIcons (gần SF Symbols); thiếu thì dùng Material.
abstract final class AppIcons {
  // Tab bar
  static const IconData courts = Icons.sports_volleyball_outlined;
  static const IconData courtsFill = Icons.sports_volleyball;
  static const IconData map = CupertinoIcons.map;
  static const IconData mapFill = CupertinoIcons.map_fill;
  static const IconData players = CupertinoIcons.person_2;
  static const IconData playersFill = CupertinoIcons.person_2_fill;
  static const IconData heart = CupertinoIcons.heart;
  static const IconData heartFill = CupertinoIcons.heart_fill;
  static const IconData person = CupertinoIcons.person;
  static const IconData personFill = CupertinoIcons.person_fill;

  // Điều hướng & hành động
  static const IconData back = CupertinoIcons.chevron_left;
  static const IconData chevronRight = CupertinoIcons.chevron_right;
  static const IconData chevronDown = CupertinoIcons.chevron_down;
  static const IconData close = CupertinoIcons.xmark;
  static const IconData clear = CupertinoIcons.xmark_circle_fill;
  static const IconData plus = CupertinoIcons.plus;
  static const IconData search = CupertinoIcons.search;
  static const IconData filter = CupertinoIcons.slider_horizontal_3;
  static const IconData share = CupertinoIcons.share;
  static const IconData more = CupertinoIcons.ellipsis;
  static const IconData edit = CupertinoIcons.pencil;
  static const IconData trash = CupertinoIcons.trash;
  static const IconData directions = CupertinoIcons.arrow_turn_up_right;
  static const IconData nearMe = CupertinoIcons.location;
  static const IconData nearMeFill = CupertinoIcons.location_fill;
  static const IconData layers = CupertinoIcons.square_stack_3d_up;

  // Thông tin
  static const IconData pin = CupertinoIcons.map_pin;
  static const IconData star = CupertinoIcons.star;
  static const IconData starFill = CupertinoIcons.star_fill;
  static const IconData phone = CupertinoIcons.phone;
  static const IconData chat = CupertinoIcons.chat_bubble;
  static const IconData clock = CupertinoIcons.clock;
  static const IconData calendar = CupertinoIcons.calendar;
  static const IconData price = Icons.payments_outlined;
  static const IconData courtCount = CupertinoIcons.square_grid_2x2;
  static const IconData surface = CupertinoIcons.square_stack_3d_up;

  // Loại sân
  static const IconData indoor = CupertinoIcons.house;
  static const IconData outdoor = CupertinoIcons.sun_max;
  static const IconData beach = Icons.beach_access_outlined;

  // Tiện ích
  static const IconData lights = CupertinoIcons.lightbulb;
  static const IconData parking = Icons.local_parking_rounded;
  static const IconData wc = Icons.wc_rounded;
  static const IconData locker = CupertinoIcons.lock;
  static const IconData shower = CupertinoIcons.drop;
  static const IconData drinks = Icons.local_drink_outlined;
}
