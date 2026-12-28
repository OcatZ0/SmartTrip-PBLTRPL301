import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/app_localizations.dart';
import '../models/trip.dart';
import '../models/weather.dart';
import 'itinerary_pdf_assets.dart';
import 'itinerary_pdf_plan.dart';
import 'pdf_map.dart';

/// Builds the itinerary PDF on the device from the trip already loaded by the
/// itinerary screen (UC-018 Mengekspor Itinerary ke PDF): a cover with the
/// whole trip, one section per day with its map, timed schedule and stop
/// cards, and a page of practical info. [ItineraryPdfAssetsLoader] fetches
/// the optional extras first; without them (offline) the PDF still builds.
class ItineraryPdfService {
  const ItineraryPdfService();

  static const _margin = 28.0;
  static const _contentWidth = 595.28 - 2 * _margin;
  static const _coverMapHeight = 250.0;
  static const _dayMapHeight = 190.0;

  static const _navy = PdfColor.fromInt(0xFF0A2440);
  static const _navySoft = PdfColor.fromInt(0xFF16476D);
  static const _sea = PdfColor.fromInt(0xFF2B6FAB);
  static const _sun = PdfColor.fromInt(0xFFF6B03C);
  static const _surface = PdfColor.fromInt(0xFFF5F7FB);
  static const _line = PdfColor.fromInt(0xFFDBE2EC);
  static const _ink = PdfColor.fromInt(0xFF14212F);
  static const _muted = PdfColor.fromInt(0xFF5D6B7C);
  static const _danger = PdfColor.fromInt(0xFFC0392B);
  static const _good = PdfColor.fromInt(0xFF1E8449);

  /// One colour per day on the overview map, repeating after eight days.
  static const _dayColors = [
    PdfColor.fromInt(0xFF2B6FAB),
    PdfColor.fromInt(0xFFE67E22),
    PdfColor.fromInt(0xFF27AE60),
    PdfColor.fromInt(0xFF8E44AD),
    PdfColor.fromInt(0xFFC0392B),
    PdfColor.fromInt(0xFF16A085),
    PdfColor.fromInt(0xFFD4AC0D),
    PdfColor.fromInt(0xFF34495E),
  ];

  static PdfColor dayColor(int dayNumber) => _dayColors[(dayNumber - 1) % _dayColors.length];

  /// The maps the PDF draws, so the loader can fetch their tiles first.
  static List<PdfMapFrame> mapFrames(ItineraryPdfPlan plan) => [
        _overviewFrame(plan),
        for (final day in plan.days)
          if (day.stops.isNotEmpty) _dayFrame(day),
      ];

  static PdfMapFrame _overviewFrame(ItineraryPdfPlan plan) =>
      PdfMapFrame.fit([for (final day in plan.days) ..._pointsOf(day)], width: _contentWidth, height: _coverMapHeight);

  static PdfMapFrame _dayFrame(PlannedDay day) =>
      PdfMapFrame.fit(_pointsOf(day), width: _contentWidth, height: _dayMapHeight);

  static List<LatLng> _pointsOf(PlannedDay day) => [
        if (day.stops.isNotEmpty && day.start != null) LatLng(day.start!.lat, day.start!.lng),
        if (day.stops.isNotEmpty && day.end != null) LatLng(day.end!.lat, day.end!.lng),
        for (final stop in day.stops) stop.point,
        for (final leg in day.legs) ...leg.path,
      ];

  Future<Uint8List> build(
    Trip trip, {
    required AppLocalizations l10n,
    ItineraryPdfAssets assets = ItineraryPdfAssets.none,
    DateTime? now,
  }) {
    final plan = ItineraryPdfPlan.of(trip);
    final text = _Text(assets.hasFont);
    final fmt = _Formats(l10n);

    final doc = pw.Document(
      title: text.clean(tripTitle(trip.title, l10n)),
      creator: 'SmartTrip Batam',
      theme: assets.hasFont ? pw.ThemeData.withFont(base: assets.regular, bold: assets.bold) : null,
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(_margin),
        maxPages: 200,
        footer: (context) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('SmartTrip Batam ${text.dot} ${text.clean(tripTitle(trip.title, l10n))}', style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
              pw.Text(l10n.pdfPage(context.pageNumber, context.pagesCount), style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
            ],
          ),
        ),
        build: (context) => [
          ..._cover(plan, assets, text, fmt),
          for (final day in plan.days) ...[
            pw.NewPage(),
            ..._daySection(plan, day, assets, text, fmt),
          ],
          pw.NewPage(),
          ..._practicalInfo(plan, assets, text, fmt, now ?? DateTime.now()),
        ],
      ),
    );
    return doc.save();
  }

  // --- cover ---

  List<pw.Widget> _cover(ItineraryPdfPlan plan, ItineraryPdfAssets assets, _Text text, _Formats fmt) {
    final trip = plan.trip;
    final lastDay = trip.dateOfDay(trip.numDays);
    final hotel = trip.hotel;

    return [
      pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: const pw.BoxDecoration(color: _navy, borderRadius: pw.BorderRadius.all(pw.Radius.circular(14))),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('SMARTTRIP BATAM ${text.dot} ITINERARY',
                style: pw.TextStyle(fontSize: 8, color: _sun, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2)),
            pw.SizedBox(height: 6),
            pw.Text(text.clean(tripTitle(trip.title, fmt.l10n)), style: pw.TextStyle(fontSize: 22, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(
              '${fmt.shortDate.format(trip.startDate)} - ${fmt.shortDate.format(lastDay)} ${text.dot} '
              '${fmt.l10n.pdfDailyHours(_hhmm(trip.dailyStartTime), _hhmm(trip.dailyEndTime))}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey300),
            ),
            if (hotel != null)
              pw.Text(fmt.l10n.pdfStartPoint(text.clean(hotel.name)), style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey300)),
          ],
        ),
      ),
      pw.SizedBox(height: 12),
      pw.Row(children: [
        _stat('${trip.numDays}', fmt.l10n.pdfStatDays),
        _stat('${plan.stops.length}', fmt.l10n.pdfStatPlaces),
        _stat('${fmt.km(plan.km)} km', fmt.l10n.pdfStatDistance),
        _stat(fmt.duration(plan.travelMinutes), fmt.l10n.pdfStatTravel),
      ]),
      pw.SizedBox(height: 10),
      _budget(plan, fmt),
      pw.SizedBox(height: 12),
      _sectionTitle(fmt.l10n.pdfRouteMap),
      pw.SizedBox(height: 6),
      _overviewFrame(plan).build(
        tiles: assets.tiles,
        offlineNote: fmt.l10n.pdfMapOffline,
        routes: [
          for (final day in plan.days)
            for (final leg in day.legs) PdfMapRoute(leg.path, dayColor(day.day.dayNumber), dashed: !leg.isRoad),
        ],
        pins: [
          for (final day in plan.days)
            for (final stop in day.stops) PdfMapPin(stop.point, '${stop.number}', dayColor(day.day.dayNumber)),
          if (plan.trip.hotel case final start?) PdfMapPin(LatLng(start.lat, start.lng), 'A', _navy, square: true),
        ],
      ),
      pw.SizedBox(height: 6),
      pw.Wrap(spacing: 10, runSpacing: 4, children: [
        for (final day in plan.days)
          if (day.stops.isNotEmpty)
            pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
              pw.Container(width: 9, height: 9, decoration: pw.BoxDecoration(color: dayColor(day.day.dayNumber), shape: pw.BoxShape.circle)),
              pw.SizedBox(width: 3),
              pw.Text(fmt.l10n.itineraryDayShort(day.day.dayNumber), style: const pw.TextStyle(fontSize: 8, color: _muted)),
            ]),
        pw.Text(fmt.l10n.pdfStartLegend, style: const pw.TextStyle(fontSize: 8, color: _muted)),
      ]),
      pw.SizedBox(height: 12),
      _composition(plan, fmt),
      if (assets.forecast.isNotEmpty) ...[
        pw.SizedBox(height: 12),
        _sectionTitle(fmt.l10n.pdfForecast),
        pw.SizedBox(height: 6),
        pw.Wrap(spacing: 6, runSpacing: 6, children: [
          for (final day in plan.days)
            if (assets.forecast[_dateOnly(day.date)] case final forecast?) _weatherTile(day, forecast, text, fmt),
        ]),
      ],
    ];
  }

  pw.Widget _stat(String value, String label) => pw.Expanded(
        child: pw.Container(
          margin: const pw.EdgeInsets.symmetric(horizontal: 3),
          padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: const pw.BoxDecoration(color: _surface, borderRadius: pw.BorderRadius.all(pw.Radius.circular(10))),
          child: pw.Column(children: [
            pw.Text(value, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: _navy)),
            pw.SizedBox(height: 2),
            pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: _muted)),
          ]),
        ),
      );

  pw.Widget _budget(ItineraryPdfPlan plan, _Formats fmt) {
    final budget = plan.trip.budgetTotal;
    final cost = plan.costIdr;
    final over = cost > budget;
    final share = budget <= 0 ? 1.0 : (cost / budget).clamp(0.0, 1.0);

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(border: pw.Border.all(color: _line), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10))),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          pw.Text(fmt.l10n.pdfBudgetEstimate(fmt.rupiah(cost), fmt.rupiah(budget)),
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink)),
          pw.Text(over ? fmt.l10n.pdfBudgetOver(fmt.rupiah(cost - budget)) : fmt.l10n.pdfBudgetLeft(fmt.rupiah(budget - cost)),
              style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: over ? _danger : _good)),
        ]),
        pw.SizedBox(height: 6),
        pw.Stack(children: [
          pw.Container(height: 7, decoration: const pw.BoxDecoration(color: _line, borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)))),
          pw.Container(
            height: 7,
            width: (_contentWidth - 24) * share,
            decoration: pw.BoxDecoration(color: over ? _danger : _sea, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
          ),
        ]),
        pw.SizedBox(height: 5),
        pw.Text(fmt.l10n.pdfBudgetNote,
            style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
      ]),
    );
  }

  pw.Widget _composition(ItineraryPdfPlan plan, _Formats fmt) {
    final l10n = fmt.l10n;
    int count(bool Function(PlannedStop stop) test) => plan.countWhere(test);
    final groups = [
      (l10n.pdfGroupType, [
        (l10n.catalogTypeAttraction, count((stop) => stop.place?.type == 'attraction')),
        (l10n.catalogTypeCulinary, count((stop) => stop.place?.type == 'culinary')),
        (l10n.tripWishlistPins, count((stop) => stop.place?.placesId == null)),
      ]),
      (l10n.pdfGroupSource, [
        (l10n.pdfYourPick, count((stop) => stop.item.isFromWishlist)),
        (l10n.itineraryRecommended, count((stop) => !stop.item.isFromWishlist)),
      ]),
      (l10n.pdfGroupSetting, [
        ('Outdoor', count((stop) => stop.place?.isOutdoor ?? false)),
        ('Indoor', count((stop) => stop.place?.placesId != null && !(stop.place?.isOutdoor ?? false))),
      ]),
    ];

    return pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
      for (final (title, rows) in groups)
        pw.Expanded(
          child: pw.Container(
            margin: const pw.EdgeInsets.symmetric(horizontal: 3),
            padding: const pw.EdgeInsets.all(10),
            decoration: const pw.BoxDecoration(color: _surface, borderRadius: pw.BorderRadius.all(pw.Radius.circular(10))),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(title, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _navySoft)),
              pw.SizedBox(height: 4),
              for (final (label, value) in rows)
                pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                  pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: _ink)),
                  pw.Text('$value', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: _ink)),
                ]),
            ]),
          ),
        ),
    ]);
  }

  pw.Widget _weatherTile(PlannedDay day, DayForecast forecast, _Text text, _Formats fmt) {
    return pw.Container(
      width: (_contentWidth - 6 * 6) / 7,
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        color: forecast.isRainy ? const PdfColor.fromInt(0xFFFDECEA) : _surface,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(children: [
        pw.Text(fmt.l10n.itineraryDayShort(day.day.dayNumber), style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: _navy)),
        pw.Text(fmt.tinyDate.format(day.date), style: const pw.TextStyle(fontSize: 7, color: _muted)),
        pw.SizedBox(height: 3),
        pw.Text(weatherLabel(forecast.weatherCode, fmt.l10n), style: const pw.TextStyle(fontSize: 7.5, color: _ink), textAlign: pw.TextAlign.center),
        pw.Text('${forecast.minTemperature.round()}-${forecast.maxTemperature.round()}${text.degree}C',
            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: _ink)),
        pw.Text(fmt.l10n.pdfRainChance(forecast.rainChance),
            style: pw.TextStyle(fontSize: 7, color: forecast.isRainy ? _danger : _muted, fontWeight: pw.FontWeight.bold)),
      ]),
    );
  }

  // --- one day ---

  List<pw.Widget> _daySection(ItineraryPdfPlan plan, PlannedDay day, ItineraryPdfAssets assets, _Text text, _Formats fmt) {
    final color = dayColor(day.day.dayNumber);
    final forecast = assets.forecast[_dateOnly(day.date)];
    final warnings = _warnings(plan, day, forecast, fmt);
    // What follows the last stop: a late lunch break, then the arrival at the day's end.
    final closing = [
      if (day.lunchBreakMinute case final lunch? when day.stops.every((stop) => stop.arriveMinute <= lunch))
        _endpointRow(lunch, fmt.l10n.pdfLunchBreak),
      if (day.end case final end?)
        _endpointRow(day.endMinute, fmt.l10n.pdfArriveAt(text.clean(end.name)) +
            (day.legToEnd == null ? '' : ' (${fmt.km(day.legToEnd!.km)} km, ${fmt.duration(day.legToEnd!.minutes)})')),
    ];

    return [
      pw.Row(children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: pw.BoxDecoration(color: color, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8))),
          child: pw.Text(fmt.l10n.itineraryDayShort(day.day.dayNumber).toUpperCase(), style: pw.TextStyle(fontSize: 10, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Text(fmt.longDate.format(day.date), style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: _navy)),
        ),
        if (forecast != null)
          pw.Text(
            '${weatherLabel(forecast.weatherCode, fmt.l10n)} ${text.dot} ${forecast.minTemperature.round()}-${forecast.maxTemperature.round()}${text.degree}C '
            '${text.dot} ${fmt.l10n.pdfRainChance(forecast.rainChance).toLowerCase()}',
            style: pw.TextStyle(fontSize: 8.5, color: forecast.isRainy ? _danger : _muted),
          ),
      ]),
      pw.SizedBox(height: 10),
      if (day.stops.isEmpty)
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: const pw.BoxDecoration(color: _surface, borderRadius: pw.BorderRadius.all(pw.Radius.circular(10))),
          child: pw.Text(fmt.l10n.pdfDayEmpty,
              style: const pw.TextStyle(fontSize: 10, color: _muted)),
        )
      else ...[
        _dayFrame(day).build(
          tiles: assets.tiles,
          offlineNote: fmt.l10n.pdfMapOffline,
          routes: [for (final leg in day.legs) PdfMapRoute(leg.path, color, dashed: !leg.isRoad)],
          pins: [
            if (day.end case final end? when day.end != day.start)
              PdfMapPin(LatLng(end.lat, end.lng), fmt.l10n.pdfEndPin, _navy, square: true),
            if (day.start case final start?) PdfMapPin(LatLng(start.lat, start.lng), 'A', _navy, square: true),
            for (final stop in day.stops) PdfMapPin(stop.point, '${stop.number}', color),
          ],
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          day.end != day.start ? fmt.l10n.pdfDayLegend(text.dot) : fmt.l10n.pdfDayLegendLoop(text.dot),
          style: const pw.TextStyle(fontSize: 7, color: _muted),
        ),
        pw.SizedBox(height: 6),
        pw.Row(children: [
          _dayFact(fmt.l10n.pdfFactDistance, '${fmt.km(day.km)} km'),
          _dayFact(fmt.l10n.pdfFactTravel, fmt.duration(day.travelMinutes)),
          _dayFact(fmt.l10n.pdfFactAtPlaces, fmt.duration(day.visitMinutes)),
          _dayFact(fmt.l10n.pdfFactCost, fmt.rupiah(day.costIdr)),
          _dayFact(fmt.l10n.pdfFactEnds, ItineraryPdfPlan.clock(day.endMinute)),
        ]),
        if (warnings.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(9),
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFFFF6E5),
              // Square corners: the pdf package cannot round a one-sided border.
              border: pw.Border(left: pw.BorderSide(color: _sun, width: 3)),
            ),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              for (final warning in warnings)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                  child: pw.Text('${text.bullet} $warning', style: const pw.TextStyle(fontSize: 8.5, color: _ink)),
                ),
            ]),
          ),
        ],
        pw.SizedBox(height: 10),
        if (day.start case final start?)
          _endpointRow(day.startMinute, fmt.l10n.pdfDepartFrom(text.clean(start.name))),
        for (final stop in day.stops) ...[
          if (day.lunchBreakMinute case final lunch? when stop.arriveMinute > lunch && !day.stops.any((other) => other.arriveMinute > lunch && other.number < stop.number))
            _endpointRow(lunch, fmt.l10n.pdfLunchBreak),
          if (stop == day.stops.last)
            // One piece that cannot break, so the day's closing line never lands alone on the next page.
            pw.Inseparable(
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [_stopCard(stop, color, assets, text, fmt), ...closing],
              ),
            )
          else
            _stopCard(stop, color, assets, text, fmt),
        ],
        if (day.stops.isEmpty) ...closing,
      ],
    ];
  }

  List<String> _warnings(ItineraryPdfPlan plan, PlannedDay day, DayForecast? forecast, _Formats fmt) => [
        if (forecast != null && forecast.isRainy && day.outdoorCount > 0)
          fmt.l10n.pdfRainWarning(forecast.rainChance, day.outdoorCount),
        if (day.overruns)
          fmt.l10n.pdfOverrunWarning(ItineraryPdfPlan.clock(day.endMinute), _hhmm(plan.trip.dailyEndTime)),
        if (day.legs.any((leg) => !leg.isRoad))
          fmt.l10n.pdfDashedWarning,
      ];

  pw.Widget _dayFact(String label, String value) => pw.Expanded(
        child: pw.Container(
          margin: const pw.EdgeInsets.symmetric(horizontal: 2),
          padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: const pw.BoxDecoration(color: _surface, borderRadius: pw.BorderRadius.all(pw.Radius.circular(8))),
          child: pw.Column(children: [
            pw.Text(value, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _navy)),
            pw.Text(label, style: const pw.TextStyle(fontSize: 7, color: _muted)),
          ]),
        ),
      );

  pw.Widget _endpointRow(int minute, String label) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 4),
        child: pw.Row(children: [
          pw.SizedBox(
            width: 46,
            child: pw.Text(ItineraryPdfPlan.clock(minute), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _navy)),
          ),
          pw.Container(
            width: 15,
            height: 15,
            alignment: pw.Alignment.center,
            decoration: const pw.BoxDecoration(color: _navy, borderRadius: pw.BorderRadius.all(pw.Radius.circular(3))),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Text(label, style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold, color: _ink))),
        ]),
      );

  pw.Widget _stopCard(PlannedStop stop, PdfColor color, ItineraryPdfAssets assets, _Text text, _Formats fmt) {
    final place = stop.place;
    final photo = place?.photoUrl == null ? null : assets.photos[place!.photoUrl];
    final navigateUrl = 'https://www.google.com/maps/dir/?api=1&destination=${stop.point.latitude},${stop.point.longitude}';
    final name = text.clean(place?.name ?? '-');

    final facts = [
      if (stop.item.isLunch) fmt.l10n.pdfLunch,
      ?typeLabel(place, fmt.l10n),
      if (place?.kecamatan case final kecamatan? when kecamatan.isNotEmpty) text.clean(kecamatan),
      if (place?.rating case final rating? when rating > 0) '${text.star} ${rating.toStringAsFixed(1)}',
      switch (place?.estimatedCostIdr) {
        // No known price: the guess in the day's total, marked as one.
        null => stop.costIdr > 0 ? fmt.l10n.pdfCostGuess(fmt.rupiah(stop.costIdr)) : null,
        0 => fmt.l10n.pdfFree,
        final cost => fmt.rupiah(cost),
      },
      fmt.l10n.pdfMinutesHere(stop.visitMinutes),
    ].whereType<String>();

    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2.5),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _line),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(10)),
      ),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(
          width: 38,
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text(ItineraryPdfPlan.clock(stop.arriveMinute), style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _navy)),
            pw.Text(fmt.l10n.pdfUntil(ItineraryPdfPlan.clock(stop.departMinute)), style: const pw.TextStyle(fontSize: 7, color: _muted)),
          ]),
        ),
        pw.Container(
          width: 17,
          height: 17,
          alignment: pw.Alignment.center,
          decoration: pw.BoxDecoration(color: color, shape: pw.BoxShape.circle),
          child: pw.Text('${stop.number}', style: pw.TextStyle(fontSize: 8, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
        ),
        pw.SizedBox(width: 8),
        pw.ClipRRect(
          horizontalRadius: 8,
          verticalRadius: 8,
          child: photo == null
              ? pw.Container(
                  width: 46,
                  height: 46,
                  color: _surface,
                  alignment: pw.Alignment.center,
                  child: pw.Text(name.isEmpty ? '?' : name.substring(0, 1).toUpperCase(),
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _line)),
                )
              : pw.Image(pw.MemoryImage(photo), width: 46, height: 46, fit: pw.BoxFit.cover),
        ),
        pw.SizedBox(width: 9),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.UrlLink(
              destination: navigateUrl,
              child: pw.Text(name, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _ink)),
            ),
            pw.SizedBox(height: 2),
            pw.Text(facts.join('  ${text.dot}  '), style: const pw.TextStyle(fontSize: 8, color: _muted)),
            pw.SizedBox(height: 3),
            pw.Wrap(spacing: 4, runSpacing: 3, children: [
              _badge(stop.item.isFromWishlist ? fmt.l10n.pdfYourPick : fmt.l10n.itineraryRecommended, stop.item.isFromWishlist ? _sea : _navySoft),
              if (place?.placesId != null) _badge((place?.isOutdoor ?? false) ? 'Outdoor' : 'Indoor', _muted),
              if (stop.item.isVisited) _badge(fmt.l10n.itineraryVisited, _good),
            ]),
            if (stop.leg case final leg?) ...[
              pw.SizedBox(height: 3),
              pw.Text(fmt.l10n.pdfFromPrevious(fmt.km(leg.km), text.dot, fmt.duration(leg.minutes)),
                  style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
            ],
          ]),
        ),
        pw.SizedBox(width: 8),
        pw.Column(children: [
          pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: navigateUrl, width: 40, height: 40, drawText: false),
          pw.SizedBox(height: 2),
          pw.Text(fmt.l10n.pdfScanForRoute, style: const pw.TextStyle(fontSize: 5.5, color: _muted)),
        ]),
      ]),
    );
  }

  pw.Widget _badge(String label, PdfColor color) => pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: color, width: 0.7),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Text(label, style: pw.TextStyle(fontSize: 7, color: color, fontWeight: pw.FontWeight.bold)),
      );

  // --- practical info ---

  List<pw.Widget> _practicalInfo(ItineraryPdfPlan plan, ItineraryPdfAssets assets, _Text text, _Formats fmt, DateTime now) {
    return [
      pw.Text(fmt.l10n.pdfPracticalInfo, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _navy)),
      pw.SizedBox(height: 12),
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            _sectionTitle(fmt.l10n.pdfEmergency),
            pw.SizedBox(height: 6),
            for (final (number, label) in [
              ('112', fmt.l10n.pdfEmergencyAll),
              ('110', fmt.l10n.pdfPolice),
              ('118 / 119', fmt.l10n.pdfAmbulance),
              ('113', fmt.l10n.pdfFireBrigade),
            ])
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
                child: pw.Row(children: [
                  pw.SizedBox(
                    width: 62,
                    child: pw.Text(number, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: _danger)),
                  ),
                  pw.Expanded(child: pw.Text(label, style: const pw.TextStyle(fontSize: 9.5, color: _ink))),
                ]),
              ),
          ]),
        ),
        pw.SizedBox(width: 16),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            _sectionTitle(fmt.l10n.pdfPacking),
            pw.SizedBox(height: 6),
            for (final item in checklist(plan, assets.forecast, fmt.l10n))
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
                child: pw.Row(children: [
                  pw.Container(
                    width: 9,
                    height: 9,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: _muted, width: 0.8),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
                    ),
                  ),
                  pw.SizedBox(width: 7),
                  pw.Expanded(child: pw.Text(item, style: const pw.TextStyle(fontSize: 9.5, color: _ink))),
                ]),
              ),
          ]),
        ),
      ]),
      pw.SizedBox(height: 18),
      _sectionTitle(fmt.l10n.pdfNotes),
      for (var line = 0; line < 8; line++)
        pw.Container(height: 24, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _line)))),
      pw.SizedBox(height: 16),
      pw.Text(
        fmt.l10n.pdfFooterNote(fmt.shortDate.format(now)),
        style: const pw.TextStyle(fontSize: 7.5, color: _muted),
      ),
    ];
  }

  /// What to pack, from the stops and the forecast.
  static List<String> checklist(ItineraryPdfPlan plan, Map<DateTime, DayForecast> forecast, AppLocalizations l10n) {
    final stops = plan.stops.toList();
    final names = stops.map((stop) => stop.place?.name.toLowerCase() ?? '');
    final rainy = forecast.values.any((day) => day.isRainy);
    final outdoor = stops.any((stop) => stop.place?.isOutdoor ?? false);
    final water = names.any((name) => name.contains('pantai') || name.contains('pulau') || name.contains('beach'));

    return [
      l10n.pdfPackId,
      l10n.pdfPackPhone,
      l10n.pdfPackCash,
      if (rainy) l10n.pdfPackUmbrella,
      if (outdoor) l10n.pdfPackSun,
      if (water) l10n.pdfPackBeach,
      if (plan.trip.numDays > 1) l10n.pdfPackMedicine,
    ];
  }

  pw.Widget _sectionTitle(String title) =>
      pw.Text(title.toUpperCase(), style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: _sea, letterSpacing: 1));

  static String? typeLabel(TripPlace? place, AppLocalizations l10n) => switch (place) {
        null => null,
        TripPlace(placesId: null) => l10n.tripWishlistPins,
        TripPlace(type: 'attraction') => l10n.catalogTypeAttraction,
        TripPlace(type: 'culinary') => l10n.catalogTypeCulinary,
        TripPlace(type: 'lodging') => l10n.catalogTypeLodging,
        _ => null,
      };

  /// WMO weather codes as used by Open-Meteo.
  static String weatherLabel(int code, AppLocalizations l10n) => switch (code) {
        0 => l10n.weatherClear,
        1 || 2 => l10n.pdfWeatherPartlyCloudy,
        3 => l10n.weatherCloudy,
        45 || 48 => l10n.weatherFog,
        >= 51 && <= 57 => l10n.pdfWeatherDrizzle,
        >= 61 && <= 67 => l10n.weatherRain,
        >= 80 && <= 82 => l10n.pdfWeatherShowers,
        >= 95 => l10n.weatherThunderstorm,
        _ => l10n.weatherCloudy,
      };

  static String _hhmm(String time) => time.length >= 5 ? time.substring(0, 5) : time;

  static DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
}

/// Text helpers that depend on the font: the app font has symbols the
/// built-in PDF font (Latin-1 only) does not.
class _Text {
  _Text(this.hasFont);

  final bool hasFont;

  String get dot => hasFont ? '·' : '-';
  String get bullet => hasFont ? '•' : '-';
  String get star => hasFont ? '★' : 'Rating';
  String get degree => '°';

  /// Characters the font cannot draw (emoji, other scripts) are swapped or
  /// dropped instead of breaking the export.
  String clean(String value) {
    const swaps = {'–': '-', '—': '-', '‘': "'", '’': "'", '“': '"', '”': '"'};
    const fontSymbols = {0x2022, 0x2192, 0x2605, 0xB7};
    final out = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      if (swaps[char] case final swap?) {
        out.write(swap);
      } else if (rune <= 0xFF || (hasFont && (rune <= 0x24F || fontSymbols.contains(rune)))) {
        out.write(char);
      }
    }
    return out.toString().trim();
  }
}

class _Formats {
  _Formats(this.l10n)
      : longDate = DateFormat('EEEE, d MMMM y', l10n.localeName),
        shortDate = DateFormat('d MMM y', l10n.localeName),
        tinyDate = DateFormat('d MMM', l10n.localeName),
        _distance = NumberFormat('0.0', l10n.localeName);

  final AppLocalizations l10n;
  final DateFormat longDate;
  final DateFormat shortDate;
  final DateFormat tinyDate;
  final _money = NumberFormat.decimalPattern('id');
  final NumberFormat _distance;

  String rupiah(int value) => 'Rp ${_money.format(value)}';
  String km(double value) => _distance.format(value);

  String duration(int minutes) {
    if (minutes < 60) return l10n.pdfMinutes(minutes);
    final rest = minutes % 60;
    return rest == 0 ? l10n.pdfHours(minutes ~/ 60) : l10n.pdfHoursMinutes(minutes ~/ 60, rest);
  }
}
