import 'package:flutter/material.dart';

/// Global route observer so screens can react to being covered/uncovered
/// by another pushed route — used by CaptureScreen to pause its camera
/// controller when Add Page/Retake pushes a second camera screen on top,
/// avoiding two CameraController instances fighting over the same camera.
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();