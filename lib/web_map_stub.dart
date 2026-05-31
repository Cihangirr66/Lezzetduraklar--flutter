import 'package:flutter/material.dart';

Widget buildEmbeddedMap({
  required String url,
  required BorderRadius borderRadius,
  double height = 280,
}) {
  return ClipRRect(
    borderRadius: borderRadius,
    child: Container(
      height: height,
      color: const Color(0xFFE5E7EB),
      alignment: Alignment.center,
      child: const Icon(Icons.map, size: 44),
    ),
  );
}
