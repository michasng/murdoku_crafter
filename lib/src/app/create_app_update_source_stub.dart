import 'app_update_source.dart';
import 'no_op_app_update_source.dart';

AppUpdateSource createPlatformAppUpdateSource() => const NoOpAppUpdateSource();
