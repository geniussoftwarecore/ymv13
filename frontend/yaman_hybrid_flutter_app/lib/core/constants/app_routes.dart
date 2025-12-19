class AppRoutes {
  // Splash & Auth Routes
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String otpVerification = '/otp-verification';
  static const String roleSelection = '/role-selection';
  static const String home = '/home';

  // Dashboard Routes
  static const String dashboard = '/dashboard';
  static const String adminDashboard = '/admin-dashboard';
  static const String salesDashboard = '/dashboard/sales';
  static const String financialDashboard = '/financial-dashboard';
  static const String engineerDashboard = '/dashboard/engineer';
  static const String supervisorDashboard = '/dashboard/supervisor';
  static const String customerDashboard = '/dashboard/customer';

  // Work Orders Routes
  static const String workOrders = '/work-orders';
  static const String workOrdersNew = '/work-orders/new';
  static const String workOrdersTasks = '/work-orders/tasks';
  static const String workOrdersSupervisor = '/work-orders/supervisor';
  static const String workOrdersDelivery = '/work-orders/delivery';
  static const String workOrdersHome = '/work-orders/home';
  static String workOrderDetails(String id) => '/work-orders/details/$id';
  static String workOrderSupervisor(String id) => '/work-orders/supervisor/$id';
  static String workOrderDelivery(String id) => '/work-orders/delivery/$id';
  static String finalInspection(String id) =>
      '/work-orders/final-inspection/$id';

  // Tasks Routes
  static const String tasks = '/tasks';
  static String taskDetails(String id) => '/tasks/details/$id';

  // Inspections Routes
  static const String inspections = '/inspections';
  static const String inspectionNew = '/inspections/new';
  static const String inspectionInitial = '/inspections/initial';
  static const String inspectionStart = '/inspections/start';
  static const String engineerInspection = '/engineer/inspection';
  static String servicesEditor(String id) => '/inspections/services-editor/$id';
  static String inspectionServices(String id) => '/inspections/services/$id';

  // Quotes Routes
  static const String quotesCreate = '/quotes/create';
  static const String quotesSign = '/quotes/sign';

  // Customers Routes
  static const String customers = '/customers';
  static const String customerNew = '/customers/new';
  static const String customerHome = '/customer_home';

  // Vehicles Routes
  static const String vehicles = '/vehicles';
  static const String vehicleNew = '/vehicles/new';

  // Chat Routes
  static const String chatList = '/chat';
  static String chatRoom(String id) => '/chat/room/$id';
  static const String chatEnhanced = '/chat/enhanced';
  static String customerChat(String id) => '/customer/chat/$id';

  // Reports Routes
  static const String reports = '/reports';
  static String reportDetails(String type) => '/reports/$type';
  static const String reportsEnhanced = '/reports/enhanced';

  // Settings Routes
  static const String settings = '/settings';

  // Services Routes
  static const String services = '/services';

  // Engineers Routes
  static const String engineers = '/engineers';
  static String engineerTaskExecution(String taskId) =>
      '/engineer/tasks/$taskId';

  // Sales Routes
  static const String sales = '/sales';
  static const String salesHome = '/sales/home';
  static String quoteDetails(String id) => '/sales/quote/details/$id';
  static String quotePreview(String id) => '/sales/quote/preview/$id';
  static String salesQuotationCreate(String id) =>
      '/sales/quotation/create/$id';
  static String salesQuotationEdit(String id) => '/sales/quotation/edit/$id';
  static String readyDelivery(String id) => '/sales/ready-delivery/$id';
  static String deliveryConfirmation(String id) =>
      '/sales/delivery-confirmation/$id';
  static String salesDelivery(String id) => '/sales/delivery/$id';
  static String salesReview(String id) => '/sales/review/$id';

  // Signature Routes
  static String customerSignature(String token) => '/signature/$token';

  // Invoice Routes
  static String invoiceDetails(String id) => '/invoice/$id';
  static String addPayment(String id) => '/invoice/$id/add-payment';
  static String paymentHistory(String id) => '/invoice/$id/payment-history';
  static String generatePdf(String id) => '/invoice/$id/generate-pdf';
  static String sendInvoice(String id) => '/invoice/$id/send-invoice';

  // Customer Dashboard Routes
  static String customerInvoice(String id) => '/customer/invoice/$id';
  static const String customerHistory = '/customer/history';

  // Quality Check Routes
  static const String qualityCheck = '/quality-check';

  // Advanced Work Order Routes
  static const String workOrderAdvanced = '/work-order-advanced';

  // AI Assistant Routes
  static const String aiAssistant = '/ai-assistant';
  static String aiAssistantWorkOrder(String id) =>
      '/ai-assistant/work-order/$id';

  // Supervisor Routes
  static String supervisorInspectionReview(String workOrderId) =>
      '/supervisor/inspection-review/$workOrderId';

  // Inventory Routes
  static const String inventory = '/inventory';

  // Warranty Routes
  static const String warranty = '/warranty';

  // Notifications Routes
  static const String notifications = '/notifications';

  // Analytics Routes
  static const String analytics = '/analytics';

  // Service History Routes
  static String serviceHistory(String vehicleId) =>
      '/service-history?vehicleId=$vehicleId';

  // Profile Routes
  static const String profile = '/profile';

  // Users Routes
  static const String users = '/users';
  static const String usersAdd = '/users/add';
  static String userDetails(String id) => '/users/$id';
  static String userEdit(String id) => '/users/$id/edit';

  // Unauthorized Routes
  static const String unauthorized = '/unauthorized';

  static String getRoleBasedDashboard(String? role) {
    if (role == null) return dashboard;
    switch (role.toLowerCase()) {
      case 'admin':
        return adminDashboard;
      case 'supervisor':
        return supervisorDashboard;
      case 'engineer':
        return engineerDashboard;
      case 'sales':
        return salesDashboard;
      case 'customer':
        return customerDashboard;
      default:
        return dashboard;
    }
  }
}
