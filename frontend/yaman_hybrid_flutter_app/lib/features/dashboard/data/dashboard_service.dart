import 'package:dio/dio.dart';
import '../../../core/api/api_constants.dart';
import '../../../core/constants/app_constants.dart';

class DashboardException implements Exception {
  final String message;
  DashboardException(this.message);

  @override
  String toString() => message;
}

class _ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'انتهت مهلة الاتصال. تحقق من اتصال الشبكة.';
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة الاستقبال. حاول مرة أخرى.';
        case DioExceptionType.badResponse:
          return 'خطأ في الخادم: ${error.response?.statusCode}';
        case DioExceptionType.connectionError:
          return 'فشل الاتصال. تأكد من تشغيل الخادم.';
        default:
          return 'خطأ في الاتصال: ${error.message}';
      }
    }
    return 'خطأ غير متوقع: $error';
  }
}

class DashboardStats {
  final int totalItems;
  final int pending;
  final int completed;
  final int inProgress;
  final double revenue;
  final List<Map<String, dynamic>> recentActivities;
  final int activeUsers;
  final int totalOrders;

  DashboardStats({
    required this.totalItems,
    required this.pending,
    required this.completed,
    required this.inProgress,
    required this.revenue,
    required this.recentActivities,
    required this.activeUsers,
    required this.totalOrders,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalItems: json['total_items'] as int? ?? 0,
      pending: json['pending'] as int? ?? 0,
      completed: json['completed'] as int? ?? 0,
      inProgress: json['in_progress'] as int? ?? 0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      recentActivities: (json['recent_activities'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
          [],
      activeUsers: json['active_users'] as int? ?? 0,
      totalOrders: json['total_orders'] as int? ?? 0,
    );
  }
}

class DashboardService {
  final Dio _dio;
  final String? _token;

  DashboardService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                sendTimeout: const Duration(seconds: 10),
                validateStatus: (status) => status != null && status < 500,
              ),
            ),
        _token = token;

  Map<String, dynamic> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<DashboardStats> getAdminDashboard() async {
    try {
      final response = await _dio.get(
        '${AppConstants.reportingServiceUrl}/dashboard/admin',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data['data'] ?? response.data);
      }
      throw DashboardException('فشل جلب لوحة التحكم: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<DashboardStats> getSupervisorDashboard() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/dashboard/supervisor',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data['data'] ?? response.data);
      }
      throw DashboardException('فشل جلب لوحة مشرف: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<DashboardStats> getEngineerDashboard() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/dashboard/engineer',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data['data'] ?? response.data);
      }
      throw DashboardException('فشل جلب لوحة مهندس: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<DashboardStats> getSalesDashboard() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/dashboard/sales',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data['data'] ?? response.data);
      }
      throw DashboardException('فشل جلب لوحة مبيعات: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<DashboardStats> getCustomerDashboard() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/dashboard/customer',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return DashboardStats.fromJson(response.data['data'] ?? response.data);
      }
      throw DashboardException('فشل جلب لوحة عميل: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<List<Map<String, dynamic>>> getWorkOrdersSummary({int limit = 5}) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}${APIEndpoints.workOrderList}?limit=$limit',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? response.data as List<dynamic>?;
        return (data ?? []).map((e) => e as Map<String, dynamic>).toList();
      }
      throw DashboardException('فشل جلب أوامر العمل: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<Map<String, dynamic>> getRevenueStats() async {
    try {
      final response = await _dio.get(
        '${AppConstants.reportingServiceUrl}${APIEndpoints.analyticsRevenue}',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return response.data['data'] ?? response.data;
      }
      throw DashboardException('فشل جلب إحصائيات الإيرادات: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<List<Map<String, dynamic>>> getEngineerPerformance() async {
    try {
      final response = await _dio.get(
        '${AppConstants.reportingServiceUrl}${APIEndpoints.analyticsEngineer}',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? response.data as List<dynamic>?;
        return (data ?? []).map((e) => e as Map<String, dynamic>).toList();
      }
      throw DashboardException('فشل جلب أداء المهندسين: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }

  Future<List<Map<String, dynamic>>> getActiveEngineers() async {
    try {
      final response = await _dio.get(
        '${AppConstants.userManagementServiceUrl}/users?role=engineer&status=active',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? response.data as List<dynamic>?;
        return (data ?? []).map((e) => e as Map<String, dynamic>).toList();
      }
      throw DashboardException('فشل جلب المهندسين النشطين: ${response.statusCode}');
    } on DioException catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    } catch (e) {
      throw DashboardException(_ErrorHandler.getErrorMessage(e));
    }
  }
}
