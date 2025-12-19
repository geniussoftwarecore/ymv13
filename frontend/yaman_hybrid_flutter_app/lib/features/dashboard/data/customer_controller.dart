import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'customer_service.dart';

class CustomerControllerState {
  final bool isLoading;
  final String? error;
  final CurrentOrderStatus? currentOrder;
  final InvoiceInfo? invoice;
  final List<ServiceImage> serviceImages;
  final List<ChatMessage> chatMessages;
  final List<ServiceHistoryItem> serviceHistory;
  final List<CustomerNotification> notifications;

  CustomerControllerState({
    this.isLoading = false,
    this.error,
    this.currentOrder,
    this.invoice,
    this.serviceImages = const [],
    this.chatMessages = const [],
    this.serviceHistory = const [],
    this.notifications = const [],
  });

  CustomerControllerState copyWith({
    bool? isLoading,
    String? error,
    CurrentOrderStatus? currentOrder,
    InvoiceInfo? invoice,
    List<ServiceImage>? serviceImages,
    List<ChatMessage>? chatMessages,
    List<ServiceHistoryItem>? serviceHistory,
    List<CustomerNotification>? notifications,
  }) {
    return CustomerControllerState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentOrder: currentOrder ?? this.currentOrder,
      invoice: invoice ?? this.invoice,
      serviceImages: serviceImages ?? this.serviceImages,
      chatMessages: chatMessages ?? this.chatMessages,
      serviceHistory: serviceHistory ?? this.serviceHistory,
      notifications: notifications ?? this.notifications,
    );
  }
}

class CustomerControllerNotifier extends StateNotifier<CustomerControllerState> {
  final CustomerService _service;

  CustomerControllerNotifier(this._service) : super(CustomerControllerState());

  Future<void> loadDashboardData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentOrder = await _service.getCurrentOrderStatus();
      final invoice = await _service.getInvoice(currentOrder.orderId);
      final images = await _service.getServiceImages(currentOrder.orderId);
      final notifications = await _service.getNotifications();

      state = state.copyWith(
        isLoading: false,
        currentOrder: currentOrder,
        invoice: invoice,
        serviceImages: images,
        notifications: notifications,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadChatMessages(int orderId) async {
    try {
      final messages = await _service.getChatThread(orderId);
      state = state.copyWith(chatMessages: messages);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> sendMessage(int orderId, String message) async {
    try {
      await _service.sendChatMessage(orderId, message);
      await loadChatMessages(orderId);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadServiceHistory() async {
    try {
      final history = await _service.getServiceHistory();
      state = state.copyWith(serviceHistory: history);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> approveQuotation(int orderId) async {
    try {
      await _service.approveQuotation(orderId);
      await loadDashboardData();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> confirmDelivery(int orderId, {String? signature}) async {
    try {
      await _service.confirmDelivery(orderId, signature: signature);
      await loadDashboardData();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final customerControllerProvider = StateNotifierProvider<CustomerControllerNotifier, CustomerControllerState>((ref) {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  return CustomerControllerNotifier(customerService);
});

final currentOrderProvider = FutureProvider<CurrentOrderStatus?>((ref) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getCurrentOrderStatus();
  } catch (e) {
    return null;
  }
});

final invoiceProvider = FutureProvider.family<InvoiceInfo?, int>((ref, orderId) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getInvoice(orderId);
  } catch (e) {
    return null;
  }
});

final serviceImagesProvider = FutureProvider.family<List<ServiceImage>, int>((ref, orderId) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getServiceImages(orderId);
  } catch (e) {
    return [];
  }
});

final chatMessagesProvider = FutureProvider.family<List<ChatMessage>, int>((ref, orderId) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getChatThread(orderId);
  } catch (e) {
    return [];
  }
});

final serviceHistoryProvider = FutureProvider<List<ServiceHistoryItem>>((ref) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getServiceHistory();
  } catch (e) {
    return [];
  }
});

final notificationsProvider = FutureProvider<List<CustomerNotification>>((ref) async {
  final customerService = ref.watch(customerServiceProvider).value ?? CustomerService();
  try {
    return await customerService.getNotifications();
  } catch (e) {
    return [];
  }
});
