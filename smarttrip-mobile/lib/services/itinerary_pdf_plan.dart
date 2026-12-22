import 'package:latlong2/latlong.dart';

import '../models/trip.dart';
import 'polyline_codec.dart';

/// The server's city speed and detour factor (ItineraryGenerator), used only
/// when the trip carries no planned times from the server.
const _averageSpeedKmh = 27.5;
const _detourFactor = 1.35;

/// Visit length for a stop without one, the server's default too.
const _defaultVisitMinutes = 60;

/// The gap the server's DaySchedule leaves between two visits.
const _gapMinutes = 10;

const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

/// One leg of a day: the road from the previous point to the next one.
class PlannedLeg {
  const PlannedLeg({required this.path, required this.km, required this.minutes, required this.isRoad});

  /// The road from OpenRouteService, or a straight line when it has none.
  final List<LatLng> path;
  final double km;
  final int minutes;

  /// False when [path] is a straight line because the leg has no route.
  final bool isRoad;

  static PlannedLeg between(LatLng from, LatLng to, String? polyline) {
    final road = polyline == null || polyline.isEmpty ? const <LatLng>[] : decodePolyline(polyline);
    if (road.length >= 2) {
      var km = 0.0;
      for (var i = 1; i < road.length; i++) {
        km += haversineKm(road[i - 1].latitude, road[i - 1].longitude, road[i].latitude, road[i].longitude);
      }
      return PlannedLeg(path: road, km: km, minutes: _minutesFor(km), isRoad: true);
    }

    final km = haversineKm(from.latitude, from.longitude, to.latitude, to.longitude) * _detourFactor;
    return PlannedLeg(path: [from, to], km: km, minutes: _minutesFor(km), isRoad: false);
  }

  static int _minutesFor(double km) => (km / _averageSpeedKmh * 60).round();
}

class PlannedStop {
  const PlannedStop({
    required this.number,
    required this.item,
    required this.leg,
    required this.arriveMinute,
    required this.departMinute,
  });

  /// 1-based order within the day, the number on the map pin.
  final int number;
  final ItineraryItem item;

  /// The way here from the previous point; null for a first stop on a day
  /// without a start point.
  final PlannedLeg? leg;

  /// Minutes after midnight.
  final int arriveMinute;
  final int departMinute;

  TripPlace? get place => item.place;
  LatLng get point => LatLng(place?.lat ?? 0, place?.lng ?? 0);
  int get visitMinutes => place?.estimatedVisitMinutes ?? _defaultVisitMinutes;
  int get costIdr => place?.budgetCostIdr ?? place?.estimatedCostIdr ?? 0;
}

class PlannedDay {
  const PlannedDay({
    required this.day,
    required this.date,
    required this.stops,
    required this.startMinute,
    required this.legToEnd,
    required this.endMinute,
    required this.dayEndMinute,
    this.lunchBreakMinute,
  });

  final ItineraryDay day;
  final DateTime date;
  final List<PlannedStop> stops;

  /// When the day starts (the trip's daily start time).
  final int startMinute;

  /// From the last stop back to where the day ends; null without stops or
  /// without an end point.
  final PlannedLeg? legToEnd;

  /// Back at the end point (or leaving the last stop without one).
  final int endMinute;

  /// The trip's daily end time.
  final int dayEndMinute;

  /// When a free lunch hour starts, the day having no eatery booked for lunch.
  final int? lunchBreakMinute;

  TripHotel? get start => day.start;
  TripHotel? get end => day.end ?? day.start;

  Iterable<PlannedLeg> get legs => [...stops.map((stop) => stop.leg).whereType<PlannedLeg>(), ?legToEnd];
  double get km => legs.fold(0, (sum, leg) => sum + leg.km);
  int get travelMinutes => legs.fold(0, (sum, leg) => sum + leg.minutes);
  int get visitMinutes => stops.fold(0, (sum, stop) => sum + stop.visitMinutes);
  int get costIdr => stops.fold(0, (sum, stop) => sum + stop.costIdr);
  int get outdoorCount => stops.where((stop) => stop.place?.isOutdoor ?? false).length;

  /// The schedule runs past the trip's daily end time.
  bool get overruns => stops.isNotEmpty && endMinute > dayEndMinute;
}

/// The itinerary as a timed schedule: where each leg goes, how long it takes
/// and when each stop is reached. The times are the ones the server planned
/// (planned_start, planned_end); only a day without them is timed here, the
/// way the server's DaySchedule does it.
class ItineraryPdfPlan {
  ItineraryPdfPlan._(this.trip, this.days);

  factory ItineraryPdfPlan.of(Trip trip) {
    final startMinute = minutesOf(trip.dailyStartTime);
    final dayEndMinute = minutesOf(trip.dailyEndTime);

    final days = [
      for (final day in trip.days) _planDay(trip, day, startMinute, dayEndMinute),
    ];
    return ItineraryPdfPlan._(trip, days);
  }

  final Trip trip;
  final List<PlannedDay> days;

  Iterable<PlannedStop> get stops => days.expand((day) => day.stops);
  double get km => days.fold(0, (sum, day) => sum + day.km);
  int get travelMinutes => days.fold(0, (sum, day) => sum + day.travelMinutes);
  int get costIdr => days.fold(0, (sum, day) => sum + day.costIdr);

  int countWhere(bool Function(PlannedStop stop) test) => stops.where(test).length;

  /// "08:00" or "08:00:00" to minutes after midnight.
  static int minutesOf(String time) {
    final parts = time.split(':');
    return (int.tryParse(parts.first) ?? 0) * 60 + (parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0);
  }

  static String clock(int minutes) {
    final wrapped = minutes % (24 * 60);
    return '${(wrapped ~/ 60).toString().padLeft(2, '0')}:${(wrapped % 60).toString().padLeft(2, '0')}';
  }

  /// Like the server's DaySchedule: start on arrival, or at opening time when
  /// early, in the first range of that day the whole visit fits in.
  static int _startAt(int arrive, int visitMinutes, Map<String, dynamic>? hours, int weekday) {
    final ranges = hours?[_dayKeys[weekday - 1]];
    if (ranges is! List) return arrive;
    for (final range in ranges) {
      if (range is! List || range.length != 2) continue;
      final open = minutesOf(range[0].toString());
      var close = minutesOf(range[1].toString());
      if (close <= open) close += 24 * 60;
      final begin = arrive > open ? arrive : open;
      if (begin + visitMinutes <= close) return begin;
    }
    return arrive;
  }

  static PlannedDay _planDay(Trip trip, ItineraryDay day, int startMinute, int dayEndMinute) {
    final stops = <PlannedStop>[];
    final weekday = trip.dateOfDay(day.dayNumber).weekday;
    final serverClock = day.items.isNotEmpty && day.items.every((item) => item.plannedStart != null);
    var clock = startMinute;
    LatLng? previous = day.start == null ? null : LatLng(day.start!.lat, day.start!.lng);

    for (final (index, item) in day.items.indexed) {
      final here = LatLng(item.place?.lat ?? 0, item.place?.lng ?? 0);
      final leg = previous == null ? null : PlannedLeg.between(previous, here, item.polylineToHere);
      final visitMinutes = item.place?.estimatedVisitMinutes ?? _defaultVisitMinutes;
      final arrive = serverClock
          ? minutesOf(item.plannedStart!)
          : _startAt(
              clock + (index > 0 ? _gapMinutes : 0) + (leg?.minutes ?? 0),
              visitMinutes,
              item.place?.openingHours,
              weekday,
            );
      final depart = arrive + visitMinutes;
      stops.add(PlannedStop(number: index + 1, item: item, leg: leg, arriveMinute: arrive, departMinute: depart));
      clock = depart;
      previous = here;
    }

    final end = day.end ?? day.start;
    final legToEnd = stops.isEmpty || end == null || previous == null
        ? null
        : PlannedLeg.between(previous, LatLng(end.lat, end.lng), day.polylineToEnd);

    return PlannedDay(
      day: day,
      date: trip.dateOfDay(day.dayNumber),
      stops: stops,
      startMinute: startMinute,
      legToEnd: legToEnd,
      endMinute: serverClock && day.plannedEnd != null ? minutesOf(day.plannedEnd!) : clock + (legToEnd?.minutes ?? 0),
      dayEndMinute: dayEndMinute,
      lunchBreakMinute: serverClock && day.plannedLunchBreak != null ? minutesOf(day.plannedLunchBreak!) : null,
    );
  }
}
