import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// Pointer devices allowed to drag the week pages.
const Set<PointerDeviceKind> calendarDragDevices = {
  PointerDeviceKind.mouse,
  PointerDeviceKind.touch,
  PointerDeviceKind.trackpad,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
};

/// Returns the ambient [ScrollBehavior] (Material, Cupertino or plain
/// widgets, as provided by the host app) with [calendarDragDevices] enabled.
ScrollBehavior calendarScrollBehavior(BuildContext context) =>
    ScrollConfiguration.of(context).copyWith(dragDevices: calendarDragDevices);
