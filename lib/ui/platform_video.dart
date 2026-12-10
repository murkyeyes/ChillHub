import 'package:material_ui/material_ui.dart';
import '../domain/models.dart';
import 'media_screens.dart';

Widget platformVideoScreen(
  Content content, {
  VoidCallback? onEnded,
  bool autoPlay = false,
  bool embedded = false,
}) => VideoScreen(
  content,
  onEnded: onEnded,
  autoPlay: autoPlay,
  embedded: embedded,
);
