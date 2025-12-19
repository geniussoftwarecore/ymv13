import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../data/models/sales_review_model.dart';

class SalesReviewException implements Exception {
  final String message;
  SalesReviewException(this.message);

  @override
  String toString() => message;
}

class SalesReviewControllerState {
  final bool isLoading;
  final String? error;
  final Quotation? quotation;
  final List<Map<String, dynamic>> previousVisits;
  final bool isSending;
  final String? sendingError;

  SalesReviewControllerState({
    this.isLoading = false,
    this.error,
    this.quotation,
    this.previousVisits = const [],
    this.isSending = false,
    this.sendingError,
  });

  SalesReviewControllerState copyWith({
    bool? isLoading,
    String? error,
    Quotation? quotation,
    List<Map<String, dynamic>>? previousVisits,
    bool? isSending,
    String? sendingError,
  }) {
    return SalesReviewControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      quotation: quotation ?? this.quotation,
      previousVisits: previousVisits ?? this.previousVisits,
      isSending: isSending ?? this.isSending,
      sendingError: sendingError,
    );
  }
}

class SalesReviewService {
  final Dio _dio;
  final String? _token;

  SalesReviewService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _token = token;

  Map<String, dynamic> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<Quotation> fetchInspectionForReview({
    required int inspectionId,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/sales/inspections/$inspectionId',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return Quotation.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      throw SalesReviewException('فشل في تحميل بيانات الفحص');
    } catch (e) {
      throw SalesReviewException('خطأ في تحميل بيانات الفحص: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchCustomerPreviousVisits({
    required int customerId,
  }) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customers/$customerId/visits',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final visits = response.data['data'] as List<dynamic>?;
        return visits?.cast<Map<String, dynamic>>() ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<void> updateServicePrice({
    required String quotationId,
    required String serviceId,
    required double finalPrice,
  }) async {
    try {
      await _dio.put(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/services/$serviceId',
        options: Options(headers: _buildHeaders()),
        data: {'final_price': finalPrice},
      );
    } catch (e) {
      throw SalesReviewException('خطأ في تحديث سعر الخدمة: $e');
    }
  }

  Future<SparePart> addSparePart({
    required String quotationId,
    required String serviceId,
    required String name,
    required double price,
    required int quantity,
    String? description,
  }) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/services/$serviceId/spare-parts',
        options: Options(headers: _buildHeaders()),
        data: {
          'name': name,
          'description': description,
          'price': price,
          'quantity': quantity,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return SparePart.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      throw SalesReviewException('فشل في إضافة قطعة غيار');
    } catch (e) {
      throw SalesReviewException('خطأ في إضافة قطعة غيار: $e');
    }
  }

  Future<void> deleteSparePart({
    required String quotationId,
    required String sparePartId,
  }) async {
    try {
      await _dio.delete(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/spare-parts/$sparePartId',
        options: Options(headers: _buildHeaders()),
      );
    } catch (e) {
      throw SalesReviewException('خطأ في حذف قطعة غيار: $e');
    }
  }

  Future<void> setDiscount({
    required String quotationId,
    double? discountAmount,
    double? discountPercentage,
  }) async {
    try {
      await _dio.put(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/discount',
        options: Options(headers: _buildHeaders()),
        data: {
          'discount_amount': discountAmount,
          'discount_percentage': discountPercentage,
        },
      );
    } catch (e) {
      throw SalesReviewException('خطأ في تعيين الخصم: $e');
    }
  }

  Future<void> setVAT({
    required String quotationId,
    required double vatPercentage,
  }) async {
    try {
      await _dio.put(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/vat',
        options: Options(headers: _buildHeaders()),
        data: {'vat_percentage': vatPercentage},
      );
    } catch (e) {
      throw SalesReviewException('خطأ في تعيين الضريبة: $e');
    }
  }

  Future<void> sendQuotation({
    required String quotationId,
    required DeliveryMethod deliveryMethod,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/send',
        options: Options(headers: _buildHeaders()),
        data: {
          'delivery_method': deliveryMethod.name,
        },
      );
    } catch (e) {
      throw SalesReviewException('خطأ في إرسال العرض: $e');
    }
  }

  Future<void> approveQuotation({
    required String quotationId,
  }) async {
    try {
      await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/sales/quotation/$quotationId/approve',
        options: Options(headers: _buildHeaders()),
      );
    } catch (e) {
      throw SalesReviewException('خطأ في الموافقة على العرض: $e');
    }
  }
}

class SalesReviewController extends StateNotifier<SalesReviewControllerState> {
  final SalesReviewService _service;

  SalesReviewController(this._service) : super(SalesReviewControllerState());

  Future<void> loadInspection({
    required int inspectionId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final quotation = await _service.fetchInspectionForReview(
        inspectionId: inspectionId,
      );

      final previousVisits = await _service.fetchCustomerPreviousVisits(
        customerId: quotation.customerId,
      );

      state = state.copyWith(
        isLoading: false,
        quotation: quotation,
        previousVisits: previousVisits,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> updateServicePrice({
    required String serviceId,
    required double finalPrice,
  }) async {
    if (state.quotation == null) return;

    try {
      await _service.updateServicePrice(
        quotationId: state.quotation!.id,
        serviceId: serviceId,
        finalPrice: finalPrice,
      );

      final updatedServices = state.quotation!.services.map((service) {
        if (service.id == serviceId) {
          return service.copyWith(finalPrice: finalPrice);
        }
        return service;
      }).toList();

      final subtotal = updatedServices.fold<double>(
        0.0,
        (sum, service) => sum + (service.finalPrice ?? 0.0),
      );

      state = state.copyWith(
        quotation: state.quotation!.copyWith(
          services: updatedServices,
          subtotal: subtotal,
        ),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> addSparePart({
    required String serviceId,
    required String name,
    required double price,
    required int quantity,
    String? description,
  }) async {
    if (state.quotation == null) return;

    try {
      final newSparePart = await _service.addSparePart(
        quotationId: state.quotation!.id,
        serviceId: serviceId,
        name: name,
        price: price,
        quantity: quantity,
        description: description,
      );

      final updatedServices = state.quotation!.services.map((service) {
        if (service.id == serviceId) {
          return service.copyWith(
            spareParts: [...service.spareParts, newSparePart],
          );
        }
        return service;
      }).toList();

      state = state.copyWith(
        quotation: state.quotation!.copyWith(
          services: updatedServices,
        ),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deleteSparePart({
    required String serviceId,
    required String sparePartId,
  }) async {
    if (state.quotation == null) return;

    try {
      await _service.deleteSparePart(
        quotationId: state.quotation!.id,
        sparePartId: sparePartId,
      );

      final updatedServices = state.quotation!.services.map((service) {
        if (service.id == serviceId) {
          return service.copyWith(
            spareParts: service.spareParts
                .where((part) => part.id != sparePartId)
                .toList(),
          );
        }
        return service;
      }).toList();

      state = state.copyWith(
        quotation: state.quotation!.copyWith(
          services: updatedServices,
        ),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> setDiscount({
    double? discountAmount,
    double? discountPercentage,
  }) async {
    if (state.quotation == null) return;

    try {
      await _service.setDiscount(
        quotationId: state.quotation!.id,
        discountAmount: discountAmount,
        discountPercentage: discountPercentage,
      );

      state = state.copyWith(
        quotation: state.quotation!.copyWith(
          discountAmount: discountAmount,
          discountPercentage: discountPercentage,
        ),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> setVAT(double vatPercentage) async {
    if (state.quotation == null) return;

    try {
      await _service.setVAT(
        quotationId: state.quotation!.id,
        vatPercentage: vatPercentage,
      );

      final newVat = (state.quotation!.subtotal * vatPercentage) / 100;

      state = state.copyWith(
        quotation: state.quotation!.copyWith(
          vat: newVat,
        ),
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> sendQuotation(DeliveryMethod deliveryMethod) async {
    if (state.quotation == null) return;

    state = state.copyWith(isSending: true, sendingError: null);
    try {
      await _service.sendQuotation(
        quotationId: state.quotation!.id,
        deliveryMethod: deliveryMethod,
      );

      state = state.copyWith(
        isSending: false,
        quotation: state.quotation!.copyWith(
          status: QuotationStatus.sent,
          sentAt: DateTime.now(),
          lastDeliveryMethod: deliveryMethod,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        sendingError: e.toString(),
      );
    }
  }

  void clearError() {
    state = state.copyWith(error: null, sendingError: null);
  }
}
