## [4.2.0]
 - Remove the dependency on `package:flutter/material.dart` and `package:flutter/cupertino.dart`; the package now builds only on `package:flutter/widgets.dart` and works with bundled Material/Cupertino, the standalone `material_ui`/`cupertino_ui` packages, or plain widgets
 - Inherit the host app's `ScrollBehavior` instead of forcing `MaterialScrollBehavior` (mouse, trackpad and stylus dragging stay enabled)
 - Default colours keep their previous values, so the default appearance is unchanged
 - Widen `intl` constraint to `>=0.19.0 <0.21.0` for compatibility with `material_ui`
 - Fix the calendar going blank when the parent rebuilds with a new `CalendarWeekController`
 - Fix `locale`, `dayOfWeek`, `month`, `minDate` and `maxDate` changes being ignored after the first build
 - Fix `previousWeek()` throwing after the calendar is removed from the tree
 - Fix `rangeWeekDate` throwing when today is outside `minDate` and `maxDate`
 - Fix an assertion error, or a blank calendar in release mode, when a calendar is replaced by a new one with the same controller
 - Fix the selected date not being shown when a controller is reused, e.g. after leaving a screen and coming back
 - Fix wrong day of week labels in the last week when it is incomplete
 - Fix `weekendsIndexes` being applied only to day of week labels and not to dates
 - Fix a date being repeated or skipped when daylight saving time changes
 - Migrate the example app to `material_ui`
 - Migrate the example iOS project to the UIScene lifecycle (minimum iOS 15.0)
 - Run widget tests without a Material ancestor and guard `lib/` against Material/Cupertino imports

## [4.1.0]
 - Add `locale` parameter to `CalendarWeek` for automatic day/month name localisation
 - Fix `showMonth` parameter not hiding month row
 - Fix locale helpers to use built-in intl symbol data
 - Add unit tests for `showMonth` parameter

## [4.0.1]
 - Update metadata

## [4.0.0]
 - Add `nextWeek()`, `previousWeek()`, `jumpToWeek(DateTime)` to `CalendarWeekController`
 - Add `physics` parameter to `CalendarWeek`
 - Refactor `DateItem` from `StatefulWidget` to `StatelessWidget` using `ValueNotifier`
 - Refactor `CalendarWeekController` with explicit `_attach`/`_detach` lifecycle
 - Remove `CacheStream` and `CacheStreamWidget` utilities
 - Fix typo in `custom_scroll_behavior.dart` (was `custom_scroll_behaiver.dart`)
 - Update example app to Material 3 with new theme and event list UI
 - Bump minimum Dart SDK requirement to `>=3.0.0`

## [3.0.3]
 - Update intl 0.19.0
 - Update supported Dart version up to 4.0.0
## [3.0.2]
 - Update CHANGELOG
## [3.0.1]
 - Update intl 0.18.1 
  
## [3.0.0] 
 - Replace `FlatButton` by `Container`
 - Use `BoxShape` for `dayShapeBorder` instead `ShapeBorder`

## [2.1.1] 
 - Support more scroll behavior

## [2.1.0] 
 - Added custom view for month header 

## [2.0.0-nullsafety.1] 
 - Support Null-Safety

## [1.1.0] 
- [Make pure package] Remove dartz, rxdart

## [1.0.3+2] 
 - Unit test comeback

## [1.0.3+1] 
 - Release 1.0.3+1

## [1.0.0] 
 - Init version


