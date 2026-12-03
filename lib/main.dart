import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/vendor/repositories/in_memory_show_repository.dart';
import 'features/vendor/repositories/show_repository.dart';
import 'features/vendor/screens/vendor_dashboard_screen.dart';
import 'features/vendor/services/image_picker_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

/// Root widget of the Vendor App.
///
/// Accepts optional [showRepository] and [imagePickerService] dependencies so
/// tests and future Firebase implementations can be injected cleanly.
class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.showRepository,
    this.imagePickerService,
  });

  final ShowRepository? showRepository;
  final ImagePickerService? imagePickerService;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final ShowRepository _showRepository;
  late final bool _ownsRepository;
  late final ImagePickerService _imagePickerService;

  @override
  void initState() {
    super.initState();
    _ownsRepository = widget.showRepository == null;
    _showRepository = widget.showRepository ?? InMemoryShowRepository();
    _imagePickerService =
        widget.imagePickerService ?? DeviceImagePickerService();
  }

  @override
  void dispose() {
    if (_ownsRepository) {
      _showRepository.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: VendorDashboardScreen(
        showRepository: _showRepository,
        imagePickerService: _imagePickerService,
      ),
    );
  }
}
