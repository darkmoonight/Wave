import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:wave/app/bootstrap/app_bootstrap.dart';

/// Startup context; overridden in `main.dart`. App/DI layer only.
final bootstrapProvider = Provider<AppBootstrap>((ref) {
  throw UnimplementedError('bootstrapProvider must be overridden');
});

/// Isar handle; only the DI layer and data repositories may use it.
final isarProvider = Provider<Isar>((ref) => ref.watch(bootstrapProvider).isar);
