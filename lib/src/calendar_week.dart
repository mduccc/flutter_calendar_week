import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_calendar_week/src/custom_scroll_behavior.dart';
import 'package:flutter_calendar_week/src/date_item.dart';
import 'package:flutter_calendar_week/src/default_colors.dart';
import 'package:flutter_calendar_week/src/models/decoration_item.dart';
import 'package:flutter_calendar_week/src/models/week_item.dart';
import 'package:flutter_calendar_week/src/strings.dart';
import 'package:flutter_calendar_week/src/utils/compare_date.dart';
import 'package:flutter_calendar_week/src/utils/find_current_week_index.dart';
import 'package:flutter_calendar_week/src/utils/separate_weeks.dart';

class CalendarWeekController {
/*
Example:
  CalendarWeek(
                controller: CalendarWeekController(),
                height: 100,
                showMonth: true,
                minDate: DateTime.now().add(
                  Duration(days: -365),
                ),
                maxDate: DateTime.now().add(
                  Duration(days: 365),
                ),

                onDatePressed: (DateTime datetime) {
                  // Do something
                },
                onDateLongPressed: (DateTime datetime) {
                // Do something
                },
                onWeekChanged: () {
                  // Do something
                },
                monthViewBuilder: (date) => Text(date.toString()),
                decorations: [
                  DecorationItem(
                      decorationAlignment: FractionalOffset.bottomRight,
                      date: DateTime.now(),
                      decoration: Icon(
                        Icons.today,
                        color: Colors.blue,
                      )),
                  DecorationItem(
                      date: DateTime.now().add(Duration(days: 3)),
                      decoration: Text(
                        'Holiday',
                        style: TextStyle(
                          color: Colors.brown,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                ],
              )
*/

  DateTime get today => DateTime.now();

  /// State of the [CalendarWeek] widget this controller is attached to
  _CalendarWeekState? _client;

  /// Returns [true] if attached to a [CalendarWeek] widget
  bool get hasClient => _client != null;

  DateTime? _selectedDate;

  /// Currently selected date; falls back to [today] if nothing selected yet
  DateTime get selectedDate => _selectedDate ?? today;

  /// All dates in the currently visible week
  List<DateTime?> get rangeWeekDate => _weeks.isNotEmpty
      ? _weeks[_currentWeekIndex].days.where((ele) => ele != null).toList()
      : [];

  int _currentWeekIndex = 0;

  final List<WeekItem> _weeks = [];

  /// Attaches this controller to [client].
  ///
  /// When a [CalendarWeek] is replaced by a new one which has the same
  /// controller, the new one is attached before the old one is disposed, so
  /// the controller is taken over from the old one.
  void _attach(
      _CalendarWeekState client, List<WeekItem> weeks, int currentWeekIndex) {
    assert(_debugCheckSingleClient(client));
    _client = client;
    _weeks
      ..clear()
      ..addAll(weeks);
    _currentWeekIndex = currentWeekIndex;
  }

  /// Reports, once the frame is complete, that the previous client still uses
  /// this controller together with [client].
  bool _debugCheckSingleClient(_CalendarWeekState client) {
    final previous = _client;
    if (previous != null && !identical(previous, client)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        assert(!previous.mounted || !identical(previous.controller, this),
            'CalendarWeekController is attached to more than one CalendarWeek');
      });
    }
    return true;
  }

  /// Detaches this controller from [client], unless another [CalendarWeek] has
  /// already taken it over.
  void _detach(_CalendarWeekState client) {
    if (!identical(_client, client)) {
      return;
    }
    _client = null;
    _currentWeekIndex = 0;
    _weeks.clear();
  }

  /// Scrolls the calendar to the week containing [date] and selects it.
  void jumpToDate(DateTime date) {
    final newIndex = findCurrentWeekIndexByDate(date, _weeks);
    if (newIndex != -1) {
      _currentWeekIndex = newIndex;
      _selectedDate = date;
      _client?._jumpToDate(date, newIndex);
    }
  }

  /// Scrolls the calendar to the week containing [date] without changing the selected date.
  void jumpToWeek(DateTime date) {
    final newIndex = findCurrentWeekIndexByDate(date, _weeks);
    if (newIndex != -1) {
      _currentWeekIndex = newIndex;
      _client?._jumpToWeek(newIndex);
    }
  }

  /// Advances the calendar to the next week without changing the selected date.
  void nextWeek() {
    if (_currentWeekIndex < _weeks.length - 1) {
      _currentWeekIndex++;
      _client?._jumpToWeek(_currentWeekIndex);
    }
  }

  /// Moves the calendar back to the previous week without changing the selected date.
  void previousWeek() {
    if (_currentWeekIndex > 0) {
      _currentWeekIndex--;
      _client?._jumpToWeek(_currentWeekIndex);
    }
  }
}

class CalendarWeek extends StatefulWidget {
  /// Calendar start from [minDate]
  final DateTime minDate;

  /// Calendar end at [maxDate]
  final DateTime maxDate;

  /// Style of months
  final Widget Function(DateTime)? monthViewBuilder;

  /// Style of day of week
  final TextStyle dayOfWeekStyle;

  /// Style of weekends days
  final TextStyle weekendsStyle;

  /// Alignment of day day of week
  final FractionalOffset monthAlignment;

  /// Style of dates
  final TextStyle dateStyle;

  /// Specify a style for today
  final TextStyle todayDateStyle;

  /// Specify a background for today
  final Color todayBackgroundColor;

  /// Specify background for date after pressed
  final Color datePressedBackgroundColor;

  /// Specify a style for date after pressed
  final TextStyle datePressedStyle;

  /// Background for dates
  final Color dateBackgroundColor;

  /// [Callback] function for press event
  final void Function(DateTime) onDatePressed;

  /// [Callback] function for long press even
  final void Function(DateTime) onDateLongPressed;

  /// Background color of calendar
  final Color backgroundColor;

  /// List contain titles day of week
  final List<String> daysOfWeek;

  /// List contain title months
  final List<String> months;

  /// BCP 47 locale tag used to auto-generate day/month labels (e.g. `'fr'`,
  /// `'ja'`, `'pt_BR'`). Ignored when explicit [dayOfWeek] or [month] lists
  /// are passed.
  final String? locale;

  /// Condition show month
  final bool monthDisplay;

  /// List contain indexes of weekends from days titles list, from 0 for Monday
  /// to 6 for Sunday. [weekendsStyle] is applied to both titles and dates of
  /// these days
  final List<int> weekendsIndexes;

  /// Margin day of week row
  final EdgeInsets marginDayOfWeek;

  /// Margin month row
  final EdgeInsets marginMonth;

  /// Shape of day
  final BoxShape dayShapeBorder;

  /// List of decorations
  final List<DecorationItem> decorations;

  /// Height of calendar
  final double height;

  /// Page controller
  final CalendarWeekController? controller;

  /// [Callback] changed week event
  final Function() onWeekChanged;

  /// Scroll physics for the week page view. Use [NeverScrollableScrollPhysics]
  /// to disable swiping.
  final ScrollPhysics? physics;

  CalendarWeek._(
      Key? key,
      this.maxDate,
      this.minDate,
      this.height,
      this.monthViewBuilder,
      this.dayOfWeekStyle,
      this.monthAlignment,
      this.dateStyle,
      this.todayDateStyle,
      this.todayBackgroundColor,
      this.datePressedBackgroundColor,
      this.datePressedStyle,
      this.dateBackgroundColor,
      this.onDatePressed,
      this.onDateLongPressed,
      this.backgroundColor,
      this.daysOfWeek,
      this.months,
      this.monthDisplay,
      this.weekendsIndexes,
      this.weekendsStyle,
      this.marginMonth,
      this.marginDayOfWeek,
      this.dayShapeBorder,
      this.decorations,
      this.controller,
      this.onWeekChanged,
      this.physics,
      this.locale)
      : assert(daysOfWeek.length == 7),
        assert(months.length == 12),
        assert(minDate.isBefore(maxDate)),
        super(key: key);

  factory CalendarWeek(
          {Key? key,
          DateTime? maxDate,
          DateTime? minDate,
          double height = 100,
          Widget Function(DateTime)? monthViewBuilder,
          TextStyle dayOfWeekStyle = const TextStyle(
              color: DefaultColors.blue, fontWeight: FontWeight.w600),
          FractionalOffset monthAlignment = FractionalOffset.center,
          TextStyle dateStyle = const TextStyle(
              color: DefaultColors.blue, fontWeight: FontWeight.w400),
          TextStyle todayDateStyle = const TextStyle(
              color: DefaultColors.orange, fontWeight: FontWeight.w400),
          Color todayBackgroundColor = DefaultColors.black12,
          Color pressedDateBackgroundColor = DefaultColors.blue,
          TextStyle pressedDateStyle = const TextStyle(
              color: DefaultColors.white, fontWeight: FontWeight.w400),
          Color dateBackgroundColor = DefaultColors.transparent,
          Function(DateTime)? onDatePressed,
          Function(DateTime)? onDateLongPressed,
          Color backgroundColor = DefaultColors.white,
          List<String>? dayOfWeek,
          List<String>? month,
          String? locale,
          bool showMonth = true,
          List<int> weekendsIndexes = weekendsIndexesDefault,
          TextStyle weekendsStyle = const TextStyle(
              color: DefaultColors.red, fontWeight: FontWeight.w600),
          EdgeInsets marginMonth = const EdgeInsets.symmetric(vertical: 4),
          EdgeInsets marginDayOfWeek = const EdgeInsets.symmetric(vertical: 4),
          BoxShape dayShapeBorder = BoxShape.circle,
          List<DecorationItem> decorations = const [],
          CalendarWeekController? controller,
          Function()? onWeekChanged,
          ScrollPhysics? physics}) =>
      CalendarWeek._(
          key,
          maxDate ?? DateTime.now().add(const Duration(days: 180)),
          minDate ?? DateTime.now().add(const Duration(days: -180)),
          height,
          monthViewBuilder,
          dayOfWeekStyle,
          monthAlignment,
          dateStyle,
          todayDateStyle,
          todayBackgroundColor,
          pressedDateBackgroundColor,
          pressedDateStyle,
          dateBackgroundColor,
          onDatePressed ?? (DateTime date) {},
          onDateLongPressed ?? (DateTime date) {},
          backgroundColor,
          dayOfWeek ?? (locale != null ? daysOfWeekForLocale(locale) : dayOfWeekDefault),
          month ?? (locale != null ? monthsForLocale(locale) : monthDefaults),
          showMonth,
          weekendsIndexes,
          weekendsStyle,
          marginMonth,
          marginDayOfWeek,
          dayShapeBorder,
          decorations,
          controller,
          onWeekChanged ?? () {},
          physics,
          locale);

  @override
  _CalendarWeekState createState() => _CalendarWeekState();
}

class _CalendarWeekState extends State<CalendarWeek> {
  /// Notifier broadcast the currently selected date to all [DateItem] widgets
  final ValueNotifier<DateTime?> _selectedDateNotifier = ValueNotifier(null);

  late PageController _pageController;

  /// Weeks of the calendar
  late List<WeekItem> _weeks;

  /// Index in [_weeks] of the visible week
  late int _weekIndex;

  final CalendarWeekController _defaultController = CalendarWeekController();

  CalendarWeekController get controller =>
      widget.controller ?? _defaultController;

  void _jumpToDate(DateTime date, int weekIndex) {
    _selectedDateNotifier.value = date;
    _jumpToWeek(weekIndex);
  }

  void _jumpToWeek(int weekIndex) {
    _weekIndex = weekIndex;
    _pageController.animateToPage(
      weekIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  List<WeekItem> _separateWeeks() => separateWeeks(
      widget.minDate, widget.maxDate, widget.daysOfWeek, widget.months);

  /// Index in [_weeks] of the first of [dates] which is in the calendar, or -1
  int _findWeekIndex(List<DateTime?> dates) {
    for (final date in dates) {
      final index =
          date != null ? findCurrentWeekIndexByDate(date, _weeks) : -1;
      if (index != -1) {
        return index;
      }
    }
    return -1;
  }

  void _setUp() {
    _weeks = _separateWeeks();

    /// A controller which was used before keeps its selected date
    _selectedDateNotifier.value = controller._selectedDate;
    final index = _findWeekIndex([controller._selectedDate, controller.today]);

    /// Show the first week when no date is in [minDate] and [maxDate]
    _weekIndex = index != -1 ? index : 0;
    controller._attach(this, _weeks, _weekIndex);
    _pageController = PageController(initialPage: _weekIndex);
  }

  /// Whether the weeks built for [oldWidget] are outdated. [minDate] and
  /// [maxDate] are compared by day because they are often derived from
  /// [DateTime.now], which differs on every build.
  bool _weeksChanged(CalendarWeek oldWidget) =>
      !compareDate(oldWidget.minDate, widget.minDate) ||
      !compareDate(oldWidget.maxDate, widget.maxDate) ||
      !listEquals(oldWidget.daysOfWeek, widget.daysOfWeek) ||
      !listEquals(oldWidget.months, widget.months);

  @override
  void initState() {
    super.initState();
    _setUp();
  }

  @override
  void didUpdateWidget(CalendarWeek oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController = oldWidget.controller ?? _defaultController;
    final controllerChanged = !identical(oldController, controller);
    final weeksChanged = _weeksChanged(oldWidget);
    if (!controllerChanged && !weeksChanged) {
      return;
    }

    final oldWeekIndex = _weekIndex;
    final visibleDates = _weeks[_weekIndex].days;
    final selectedDate = _selectedDateNotifier.value ?? controller.today;
    if (weeksChanged) {
      _weeks = _separateWeeks();
    }

    /// Keep the visible week, unless the new controller was used before and
    /// has its own selected date
    final index = _findWeekIndex([
      if (controllerChanged) controller._selectedDate,
      if (visibleDates.any((date) => compareDate(date, selectedDate)))
        selectedDate,
      visibleDates.first,
    ]);
    _weekIndex = index != -1 ? index : _weekIndex.clamp(0, _weeks.length - 1);

    if (controllerChanged) {
      oldController._detach(this);
      controller._selectedDate ??= _selectedDateNotifier.value;
      _selectedDateNotifier.value = controller._selectedDate;
      if (oldWidget.controller == null) {
        _defaultController._selectedDate = null;
      }
    }
    controller._attach(this, _weeks, _weekIndex);

    if (_weekIndex != oldWeekIndex) {
      /// The new [PageController] also gives the [PageView] a new key, so it
      /// opens at [_weekIndex] without reporting a week change.
      final oldPageController = _pageController;
      _pageController = PageController(initialPage: _weekIndex);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => oldPageController.dispose());
    }
  }

  @override
  Widget build(BuildContext context) => _body();

  Widget _body() => Container(
      color: widget.backgroundColor,
      width: double.infinity,
      height: widget.height,
      child: ScrollConfiguration(
        behavior: calendarScrollBehavior(context),
        child: PageView.builder(
          key: ObjectKey(_pageController),
          controller: _pageController,
          physics: widget.physics,
          itemCount: _weeks.length,
          onPageChanged: (currentPage) {
            _weekIndex = currentPage;
            controller._currentWeekIndex = currentPage;
            widget.onWeekChanged();
          },
          itemBuilder: (_, i) => _week(_weeks[i]),
        ),
      ));

  Widget _week(WeekItem weeks) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          if (widget.monthDisplay)
            (widget.monthViewBuilder != null &&
                    weeks.days.firstWhere((el) => el != null) != null)
                ? widget.monthViewBuilder!(
                    weeks.days.firstWhere((el) => el != null)!)
                : _monthItem(weeks.month),
          _dayOfWeek(weeks),
          Expanded(child: _dates(weeks.days))
        ],
      );

  Widget _monthItem(String title) => Align(
        alignment: widget.monthAlignment,
        child: Container(
            margin: widget.marginMonth,
            child: Text(
              title,
              style: const TextStyle(
                  color: DefaultColors.blue, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            )),
      );

  /// Whether [weekday], as in [DateTime.weekday], is a weekend
  bool _isWeekend(int weekday) => widget.weekendsIndexes.contains(weekday - 1);

  /// Weekends are found by position because titles can be the same, e.g. 'S'
  /// for both Saturday and Sunday
  Widget _dayOfWeek(WeekItem week) {
    final firstWeekday = week.days.first!.weekday;
    return Container(
      margin: widget.marginDayOfWeek,
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (int i = 0; i < week.dayOfWeek.length; i++)
              _dayOfWeekItem(week.dayOfWeek[i],
                  _isWeekend((firstWeekday - 1 + i) % maxDayOfWeek + 1))
          ]),
    );
  }

  Widget _dayOfWeekItem(String title, bool isWeekend) => Container(
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 50,
          child: Text(
            title,
            style: isWeekend ? widget.weekendsStyle : widget.dayOfWeekStyle,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ));

  Widget _dates(List<DateTime?> dates) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: dates.map(_dateItem).toList());

  Widget _dateItem(DateTime? date) => DateItem(
      today: controller.today,
      date: date,
      dateStyle: compareDate(date, controller.today)
          ? widget.todayDateStyle
          : date != null && _isWeekend(date.weekday)
              ? widget.weekendsStyle
              : widget.dateStyle,
      pressedDateStyle: widget.datePressedStyle,
      backgroundColor: widget.dateBackgroundColor,
      todayBackgroundColor: widget.todayBackgroundColor,
      pressedBackgroundColor: widget.datePressedBackgroundColor,
      decorationAlignment: () {
        if (widget.decorations.isNotEmpty) {
          final matches = widget.decorations
              .where((ele) => compareDate(ele.date, date))
              .toList();
          return matches.isNotEmpty
              ? matches[0].decorationAlignment
              : FractionalOffset.center;
        }
        return FractionalOffset.center;
      }(),
      dayShapeBorder: widget.dayShapeBorder,
      onDatePressed: (datePressed) {
        controller._selectedDate = datePressed;
        widget.onDatePressed(datePressed);
      },
      onDateLongPressed: (datePressed) {
        controller._selectedDate = datePressed;
        widget.onDateLongPressed(datePressed);
      },
      decoration: () {
        if (widget.decorations.isNotEmpty) {
          final matches = widget.decorations
              .where((ele) => compareDate(ele.date, date))
              .toList();
          return matches.isNotEmpty ? matches[0].decoration : null;
        }
        return null;
      }(),
      selectedDateNotifier: _selectedDateNotifier);

  @override
  void dispose() {
    controller._detach(this);
    _pageController.dispose();
    _selectedDateNotifier.dispose();
    super.dispose();
  }
}
