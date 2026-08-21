import 'package:auth_flow_app/core/di/auth_injection_container.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  /// Auth Feature 
  await authInjectionContainer();
}
