import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/platform_phone_input_output_service.dart';
import '../domain/phone_input_output_service.dart';

typedef PhoneInputOutputServiceFactory = PhoneInputOutputService Function();

final phoneInputOutputServiceFactoryProvider =
    Provider<PhoneInputOutputServiceFactory>(
      (ref) => PlatformPhoneInputOutputService.new,
    );
