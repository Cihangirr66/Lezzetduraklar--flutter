// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

final Set<String> _registeredMapViews = {};

Widget buildEmbeddedMap({
  required String url,
  required double latitude,
  required double longitude,
  required List<({double latitude, double longitude, String label})> markers,
  required BorderRadius borderRadius,
  double height = 280,
}) {
  final viewType = 'lezzet-map-${url.hashCode}';
  if (_registeredMapViews.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      return html.IFrameElement()
        ..src = url
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.pointerEvents = 'none'
        ..allowFullscreen = true
        ..setAttribute('loading', 'lazy');
    });
  }

  return ClipRRect(
    borderRadius: borderRadius,
    child: SizedBox(
      height: height,
      child: HtmlElementView(viewType: viewType),
    ),
  );
}
