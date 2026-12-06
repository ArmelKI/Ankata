import 'package:dio/dio.dart';

import '../services/api_service.dart';

const demoOrigin = 'Ouagadougou';
const demoDestination = 'Bobo-Dioulasso';

ApiService createDemoApi() {
  final dio = Dio(BaseOptions(baseUrl: 'https://ankata-demo.invalid'));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    if (options.method != 'GET' || options.path != '/lines/search') {
      handler.reject(DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: 404,
          data: {'message': 'Ce parcours est indisponible dans la démo.'},
        ),
      ));
      return;
    }
    final from = options.queryParameters['originCity'];
    final to = options.queryParameters['destinationCity'];
    final supported = (from == demoOrigin && to == demoDestination) ||
        (from == demoDestination && to == demoOrigin);
    handler.resolve(Response(
      requestOptions: options,
      statusCode: 200,
      data: {
        'lines': supported
            ? [
                _mockLine('demo-savana', 'Les Cars du Karité', '$from', '$to',
                    6500, 7),
                _mockLine(
                    'demo-horizon', 'Horizon Voyage', '$from', '$to', 8500, 10),
              ]
            : <Map<String, dynamic>>[],
      },
    ));
  }));
  return ApiService(dio: dio);
}

Map<String, dynamic> _mockLine(
    String id, String company, String from, String to, int price, int hour) {
  final departure = '$hour'.padLeft(2, '0');
  return {
    'id': id,
    'company_id': id,
    'company_name': company,
    'origin_city': from,
    'destination_city': to,
    'base_price': price,
    'estimated_duration_minutes': 300,
    'schedules': [
      {
        'id': '$id-depart',
        'departure_time': '$departure:30:00',
        'arrival_time': '${hour + 5}:30:00',
        'available_seats': hour == 7 ? 8 : 20,
        'is_vip': hour != 7,
        'stops': <Map<String, dynamic>>[],
      }
    ]
  };
}
