import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/financial_dashboard_model.dart';

abstract class FinancialDashboardRemoteDataSource {
  Future<FinancialDashboardModel> getFinancialDashboard({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  });
}

class FinancialDashboardRemoteDataSourceImpl
    implements FinancialDashboardRemoteDataSource {
  final Dio _dio;

  FinancialDashboardRemoteDataSourceImpl({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                receiveTimeout: const Duration(seconds: 30),
                connectTimeout: const Duration(seconds: 30),
                sendTimeout: const Duration(seconds: 30),
              ),
            );

  @override
  Future<FinancialDashboardModel> getFinancialDashboard({
    String? startDate,
    String? endDate,
    String? paymentMethod,
    String? engineerId,
    String? serviceType,
  }) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (startDate != null) queryParameters['start_date'] = startDate;
      if (endDate != null) queryParameters['end_date'] = endDate;
      if (paymentMethod != null) queryParameters['payment_method'] = paymentMethod;
      if (engineerId != null) queryParameters['engineer_id'] = engineerId;
      if (serviceType != null) queryParameters['service_type'] = serviceType;

      final response = await _dio.get(
        '/dashboard/financial',
        queryParameters: queryParameters.isNotEmpty ? queryParameters : null,
      );

      if (response.statusCode == 200 && response.data != null) {
        return FinancialDashboardModel.fromJson(
            response.data as Map<String, dynamic>);
      }
      throw Exception('Failed to fetch financial dashboard');
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch financial dashboard',
      );
    } catch (e) {
      throw Exception('An error occurred while fetching dashboard: $e');
    }
  }
}
