import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../authorization/authorization_helper.dart';
import '../mock/mock_auth_repository.dart';
import '../constants/app_routes.dart';
import '../../features/auth/domain/models/user_role.dart';
import '../../features/work_orders/presentation/pages/final_inspection_screen.dart'
    as supervisor_final_inspection;

import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/otp_verification_page.dart';
import '../../features/role_selection/presentation/pages/role_selection_page_secure.dart';
import '../../features/dashboard/presentation/pages/dashboard_screen.dart';
import '../../features/dashboard/presentation/pages/dashboard_customer.dart' as dashboard_customer;
import '../../features/dashboard/presentation/pages/dashboard_engineer.dart' as dashboard_engineer;
import '../../features/dashboard/presentation/pages/dashboard_supervisor.dart' as dashboard_supervisor;
import '../../features/dashboard/presentation/pages/customer_dashboard.dart';
import '../../features/dashboard/presentation/pages/customer_invoice_screen.dart';
import '../../features/dashboard/presentation/pages/customer_history_screen.dart';
import '../../features/dashboard/presentation/pages/customer_chat_screen.dart';
import '../../features/dashboard/presentation/pages/final_inspection_screen.dart';
import '../../features/dashboard/data/supervisor_controller.dart';
import '../../features/work_orders/presentation/pages/work_order_list_page.dart';
import '../../features/work_orders/presentation/pages/work_orders_page.dart';
import '../../features/work_orders/presentation/pages/task_list_page.dart';
import '../../features/work_orders/presentation/pages/supervisor_dashboard_page.dart';
import '../../features/work_orders/presentation/pages/delivery_page.dart';
import '../../features/inspections/presentation/pages/inspection_list_page_new.dart';
import '../../features/inspections/presentation/pages/inspection_details_page.dart';
import '../../features/inspections/presentation/pages/inspection_wizard_page.dart';
import '../../features/inspections/presentation/pages/deal_confirmation_page.dart';
import '../../features/inspections/presentation/pages/initial_inspection_page.dart';
import '../../features/inspections/presentation/pages/inspection_start_screen.dart';
import '../../features/inspections/presentation/pages/inspection_screen.dart';
import '../../features/inspections/presentation/pages/service_assignment_screen.dart';
import '../../features/inspections/presentation/pages/services_editor_screen.dart';
import '../../features/inspections/data/models/inspection_models_extended.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/quotes/presentation/pages/create_quote_page.dart';
import '../../features/quotes/presentation/pages/electronic_signature_page.dart';
import '../../features/customers/presentation/pages/customers_list_page_production.dart';
import '../../features/customers/presentation/pages/customers_page.dart';
import '../../features/vehicles/presentation/pages/vehicle_list_page.dart';
import '../../features/vehicles/presentation/pages/vehicles_page.dart';
import '../../features/chat/presentation/pages/enhanced_chat_page.dart';
import '../../features/chat/presentation/pages/chat_list_page.dart';
import '../../features/chat/presentation/pages/chat_room_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_assistant_page.dart';
import '../../features/ai_assistant/presentation/pages/ai_work_order_assistant_page.dart';
import '../../features/reports/presentation/pages/reports_home_page.dart';
import '../../features/reports/presentation/pages/report_details_page.dart';
import '../../features/reports/presentation/pages/enhanced_reports_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/services/presentation/pages/services_management_page.dart';
import '../../features/engineers/presentation/pages/engineers_management_page.dart';
import '../../features/engineers/presentation/pages/engineer_task_execution_screen.dart';
import '../../features/sales/presentation/pages/sales_dashboard_page.dart';
import '../../features/sales/presentation/pages/sales_home_page.dart';
import '../../features/sales/presentation/pages/quote_details_page.dart';
import '../../features/sales/presentation/pages/quote_preview_page.dart';
import '../../features/sales/presentation/pages/quotation_creation_screen.dart';
import '../../features/sales/presentation/pages/quotation_edit_screen.dart';
import '../../features/sales/presentation/pages/ready_for_delivery_screen.dart';
import '../../features/sales/presentation/pages/delivery_confirmation_screen.dart';
import '../../features/sales/presentation/pages/delivery_screen.dart';
import '../../features/sales/presentation/pages/sales_review_screen.dart';
import '../../features/signature/presentation/screens/customer_signature_screen.dart';
import '../../features/invoice/presentation/screens/full_invoice_screen.dart';
import '../../features/invoice/presentation/screens/add_payment_screen.dart';
import '../../features/invoice/presentation/screens/payment_history_screen.dart';
import '../../features/invoice/presentation/screens/generate_pdf_screen.dart';
import '../../features/invoice/presentation/screens/send_invoice_screen.dart';
import '../../features/dashboard/data/sales_controller.dart';
import '../../features/work_orders/presentation/pages/quality_check_page.dart';
import '../../features/work_orders/presentation/pages/advanced_work_order_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/dashboard/presentation/screens/financial_dashboard_screen.dart';
import '../../features/inventory/presentation/pages/inventory_management_page.dart';
import '../../features/warranty/presentation/pages/warranty_management_page.dart';
import '../../features/notifications/presentation/pages/notifications_center_page.dart';
import '../../features/analytics/presentation/pages/analytics_dashboard_page.dart';
import '../../features/service_history/presentation/pages/service_history_page.dart';
import '../../features/work_orders/presentation/pages/work_orders_home_page.dart';
import '../../features/work_orders/presentation/pages/work_order_details_page.dart';
import '../../features/work_orders/presentation/pages/supervisor_review_page.dart';
import '../../features/work_orders/presentation/pages/vehicle_delivery_page.dart';
import '../../features/work_orders/presentation/pages/tasks_home_page.dart';
import '../../features/work_orders/presentation/pages/task_details_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/unauthorized_page.dart';
import '../../features/users/presentation/pages/users_list_page.dart';
import '../../features/users/presentation/pages/add_user_page.dart';
import '../../features/users/presentation/pages/edit_user_page.dart';
import '../../features/users/presentation/pages/user_details_page.dart';

class NavigationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/splash',
    routes: [
      // Splash Screen Route
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/otp-verification',
        name: 'otp-verification',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return OtpVerificationPage(email: email);
        },
      ),
      GoRoute(
        path: '/role-selection',
        name: 'role-selection',
        builder: (context, state) => const SecureRoleSelectionPage(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),

      // Role-Based Dashboard Routes
      GoRoute(
        path: AppRoutes.adminDashboard,
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.salesDashboard,
        name: 'sales-dashboard',
        builder: (context, state) => const SalesDashboardPage(),
      ),
      GoRoute(
        path: AppRoutes.financialDashboard,
        name: 'financial-dashboard',
        builder: (context, state) => const FinancialDashboardScreen(),
      ),
      GoRoute(
        path: '/quality_check',
        name: 'quality_check',
        builder: (context, state) {
          final workOrderNumber =
              state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return QualityCheckPage(workOrderNumber: workOrderNumber);
        },
      ),
      GoRoute(
        path: AppRoutes.customerHome,
        name: 'customer-home',
        builder: (context, state) => const CustomersListPageProduction(),
      ),

      // Main App Routes
      GoRoute(
        path: AppRoutes.dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.customerDashboard,
        name: 'dashboard-customer',
        builder: (context, state) => const dashboard_customer.DashboardCustomerPage(),
      ),
      GoRoute(
        path: AppRoutes.engineerDashboard,
        name: 'dashboard-engineer',
        builder: (context, state) => const dashboard_engineer.DashboardEngineerPage(),
      ),
      GoRoute(
        path: AppRoutes.supervisorDashboard,
        name: 'dashboard-supervisor',
        builder: (context, state) => const dashboard_supervisor.DashboardSupervisorPage(),
      ),

      // Work Orders Routes
      GoRoute(
        path: '/work-orders',
        name: 'work-orders',
        builder: (context, state) => const WorkOrderListPage(),
      ),
      GoRoute(
        path: '/work-orders/new',
        name: 'work-order-new',
        builder: (context, state) => const WorkOrdersPage(),
      ),
      GoRoute(
        path: '/work-orders/tasks',
        name: 'work-orders-tasks',
        builder: (context, state) => const TaskListPage(),
      ),
      GoRoute(
        path: '/work-orders/supervisor',
        name: 'work-orders-supervisor',
        builder: (context, state) => const SupervisorDashboardPage(),
      ),
      GoRoute(
        path: '/work-orders/delivery',
        name: 'work-orders-delivery',
        builder: (context, state) => const DeliveryPage(),
      ),

      GoRoute(
        path: '/work-orders/home',
        name: 'work-orders-home',
        builder: (context, state) => const WorkOrdersHomePage(),
      ),

      GoRoute(
        path: '/work-orders/details/:id',
        name: 'work-order-details',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return WorkOrderDetailsPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/work-orders/supervisor/:id',
        name: 'work-order-supervisor',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return SupervisorReviewPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/work-orders/delivery/:id',
        name: 'work-order-delivery',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final workOrder = state.extra as dynamic;
          return VehicleDeliveryPage(id: workOrderId, workOrder: workOrder);
        },
      ),

      GoRoute(
        path: '/tasks',
        name: 'tasks',
        builder: (context, state) => const TasksHomePage(),
      ),

      GoRoute(
        path: '/tasks/details/:id',
        name: 'task-details',
        builder: (context, state) {
          final taskId = state.pathParameters['id'] ?? '0';
          final task = state.extra as dynamic;
          return TaskDetailsPage(id: taskId, task: task);
        },
      ),

      // Inspections Routes
      GoRoute(
        path: '/inspections',
        name: 'inspections',
        builder: (context, state) => const InspectionListPageNew(),
      ),
      GoRoute(
        path: '/inspections/:id',
        name: 'inspection-details',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '0';
          final inspectionId = int.tryParse(id) ?? 0;
          return InspectionDetailsPage(inspectionId: inspectionId);
        },
      ),
      GoRoute(
        path: '/inspections/:id/deal',
        name: 'inspection-deal',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '0';
          final inspectionId = int.tryParse(id) ?? 0;
          return DealConfirmationPage(inspectionId: inspectionId);
        },
      ),
      GoRoute(
        path: '/inspections/new',
        name: 'inspection-new',
        builder: (context, state) => const InspectionWizardPage(),
      ),
      GoRoute(
        path: '/inspections/initial',
        name: 'inspection-initial',
        builder: (context, state) => const InitialInspectionPage(),
      ),
      GoRoute(
        path: '/inspections/start',
        name: 'inspection-start',
        builder: (context, state) => const InspectionStartScreen(),
      ),
      GoRoute(
        path: '/engineer/inspection',
        name: 'engineer-inspection',
        builder: (context, state) => const InspectionScreen(),
      ),
      GoRoute(
        path: '/inspections/services-editor/:id',
        name: 'services-editor',
        builder: (context, state) {
          final inspectionId = state.pathParameters['id'] ?? '';
          final problems = state.extra is Map<String, dynamic>
              ? (state.extra as Map<String, dynamic>)['problems'] as List<InspectionProblem>?
              : null;
          final services = state.extra is Map<String, dynamic>
              ? (state.extra as Map<String, dynamic>)['services'] as List<ProposedService>?
              : null;

          if (problems != null && services != null) {
            return ServicesEditorScreen(
              inspectionId: inspectionId,
              problems: problems,
              existingServices: services,
            );
          }
          return const Scaffold(
            body: Center(
              child: Text('خطأ: لم يتم تحميل البيانات'),
            ),
          );
        },
      ),
      GoRoute(
        path: '/inspections/services/:id',
        name: 'inspection-services',
        builder: (context, state) {
          final inspectionId = state.pathParameters['id'] ?? '0';
          return ServiceAssignmentScreen(
            inspectionId: int.tryParse(inspectionId) ?? 0,
          );
        },
      ),
      GoRoute(
        path: '/work-orders/final-inspection/:id',
        name: 'final-inspection',
        builder: (context, state) {
          final item = state.extra as ReadyForInspectionItem?;
          if (item == null) {
            return const Scaffold(
              body: Center(
                child: Text('خطأ: لم يتم تحميل البيانات'),
              ),
            );
          }
          return FinalInspectionScreen(item: item);
        },
      ),

      // Quotes Routes
      GoRoute(
        path: '/quotes/create',
        name: 'quote-create',
        builder: (context, state) {
          // Extract parameters from state
          final inspectionId = state.uri.queryParameters['inspectionId'];
          final inspectionServices = state.extra as List<Map<String, dynamic>>?;
          final customerInfo = state.extra as Map<String, dynamic>?;
          final vehicleInfo = state.extra as Map<String, dynamic>?;

          return CreateQuotePage(
            inspectionId: int.tryParse(inspectionId ?? '') ?? 0,
            inspectionServices: inspectionServices ?? [],
            customerInfo: customerInfo ?? {},
            vehicleInfo: vehicleInfo ?? {},
          );
        },
      ),
      GoRoute(
        path: '/quotes/sign',
        name: 'quote-sign',
        builder: (context, state) {
          final quoteId = state.uri.queryParameters['quoteId'];
          final quoteNumber = state.uri.queryParameters['quoteNumber'];
          final totalAmount = state.uri.queryParameters['totalAmount'];
          final items = state.extra as List<Map<String, dynamic>>?;

          return ElectronicSignaturePage(
            quoteId: int.tryParse(quoteId ?? '') ?? 0,
            quoteNumber: quoteNumber ?? '',
            totalAmount: double.tryParse(totalAmount ?? '') ?? 0.0,
            items: items ?? [],
          );
        },
      ),

      // Customers Routes
      GoRoute(
        path: '/customers',
        name: 'customers',
        builder: (context, state) => const CustomersListPageProduction(),
      ),
      GoRoute(
        path: '/customers/new',
        name: 'customer-new',
        builder: (context, state) => const CustomersPage(),
      ),

      // Vehicles Routes
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (context, state) => const VehicleListPage(),
      ),
      GoRoute(
        path: '/vehicles/new',
        name: 'vehicle-new',
        builder: (context, state) => const VehiclesPage(),
      ),

      // Chat Routes
      GoRoute(
        path: '/chat',
        name: 'chat-list',
        builder: (context, state) => const ChatListPage(),
      ),
      GoRoute(
        path: '/chat/room/:id',
        name: 'chat-room',
        builder: (context, state) {
          final chatId = state.pathParameters['id'] ?? '';
          final chatRoom = state.extra as dynamic;
          return ChatRoomPage(chatId: chatId, chatRoom: chatRoom);
        },
      ),
      GoRoute(
        path: '/chat/enhanced',
        name: 'chat-enhanced',
        builder: (context, state) => const EnhancedChatPage(),
      ),

      // Reports Routes
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsHomePage(),
      ),
      GoRoute(
        path: '/reports/:type',
        name: 'report-details',
        builder: (context, state) {
          final reportType = state.pathParameters['type'] ?? 'revenue';
          return ReportDetailsPage(reportType: reportType);
        },
      ),
      GoRoute(
        path: '/reports/enhanced',
        name: 'reports-enhanced',
        builder: (context, state) => const EnhancedReportsPage(),
      ),

      // Settings Routes
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),

      // Services Management Route
      GoRoute(
        path: '/services',
        name: 'services',
        builder: (context, state) => const ServicesManagementPage(),
      ),

      // Engineers Management Route
      GoRoute(
        path: '/engineers',
        name: 'engineers',
        builder: (context, state) => const EngineersManagementPage(),
      ),

      // Sales Dashboard Route
      GoRoute(
        path: '/sales',
        name: 'sales',
        builder: (context, state) => const SalesDashboardPage(),
      ),

      // Sales Home Page Route
      GoRoute(
        path: '/sales/home',
        name: 'sales-home',
        builder: (context, state) => const SalesHomePage(),
      ),

      // Quote Details Page Route
      GoRoute(
        path: '/sales/quote/details/:id',
        name: 'quote-details',
        builder: (context, state) {
          final inspectionId = state.pathParameters['id'] ?? '0';
          final inspection = state.extra as dynamic;
          return QuoteDetailsPage(
            inspectionId: inspectionId,
            inspection: inspection,
          );
        },
      ),

      // Quote Preview Page Route
      GoRoute(
        path: '/sales/quote/preview/:id',
        name: 'quote-preview',
        builder: (context, state) {
          final quoteId = state.pathParameters['id'] ?? '0';
          final quote = state.extra as dynamic;
          return QuotePreviewPage(quoteId: quoteId, quote: quote);
        },
      ),

      // Quotation Creation Route
      GoRoute(
        path: '/sales/quotation/create/:id',
        name: 'sales-quotation-create',
        builder: (context, state) {
          final inspectionId = state.pathParameters['id'] ?? '0';
          final inspectionItem = state.extra as PendingInspectionItem?;
          if (inspectionItem == null) {
            return const Scaffold(
              body: Center(
                child: Text('خطأ: لم يتم تحميل بيانات الفحص'),
              ),
            );
          }
          return QuotationCreationScreen(
            inspectionId: int.tryParse(inspectionId) ?? 0,
            inspectionItem: inspectionItem,
          );
        },
      ),

      // Quotation Edit Route
      GoRoute(
        path: '/sales/quotation/edit/:id',
        name: 'sales-quotation-edit',
        builder: (context, state) {
          final quotationId = state.pathParameters['id'] ?? '0';
          final quotation = state.extra as PendingQuotation?;
          if (quotation == null) {
            return const Scaffold(
              body: Center(
                child: Text('خطأ: لم يتم تحميل بيانات العرض'),
              ),
            );
          }
          return QuotationEditScreen(
            quotationId: int.tryParse(quotationId) ?? 0,
            quotation: quotation,
          );
        },
      ),

      // Ready for Delivery Route
      GoRoute(
        path: '/sales/ready-delivery/:id',
        name: 'sales-ready-delivery',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          return ReadyForDeliveryScreen(workOrderId: workOrderId);
        },
      ),

      // Delivery Confirmation Route
      GoRoute(
        path: '/sales/delivery-confirmation/:id',
        name: 'sales-delivery-confirmation',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          return DeliveryConfirmationScreen(workOrderId: workOrderId);
        },
      ),

      // Customer E-Signature Route
      GoRoute(
        path: '/signature/:token',
        name: 'customer-signature',
        builder: (context, state) {
          final token = state.pathParameters['token'] ?? '';
          return CustomerSignatureScreen(token: token);
        },
      ),

      // Full Invoice Route
      GoRoute(
        path: '/invoice/:id',
        name: 'invoice-details',
        builder: (context, state) {
          final invoiceId = state.pathParameters['id'] ?? '';
          final userRole = state.extra as String?;
          return FullInvoiceScreen(invoiceId: invoiceId, userRole: userRole);
        },
      ),

      // Add Payment Route
      GoRoute(
        path: '/invoice/:id/add-payment',
        name: 'add-payment',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final invoice = extra?['invoice'];
          final userId = extra?['userId'] as String? ?? '';
          final onPaymentAdded = extra?['onPaymentAdded'] as VoidCallback? ?? () {};

          if (invoice == null) {
            return const Scaffold(
              body: Center(
                child: Text('Error: Invoice data not provided'),
              ),
            );
          }

          return AddPaymentScreen(
            invoice: invoice,
            userId: userId,
            onPaymentAdded: onPaymentAdded,
          );
        },
      ),

      // Payment History Route
      GoRoute(
        path: '/invoice/:id/payment-history',
        name: 'payment-history',
        builder: (context, state) {
          final invoice = state.extra as dynamic;
          if (invoice == null) {
            return const Scaffold(
              body: Center(
                child: Text('Error: Invoice data not provided'),
              ),
            );
          }
          return PaymentHistoryScreen(invoice: invoice);
        },
      ),

      // Generate PDF Route
      GoRoute(
        path: '/invoice/:id/generate-pdf',
        name: 'generate-pdf',
        builder: (context, state) {
          final invoice = state.extra as dynamic;
          if (invoice == null) {
            return const Scaffold(
              body: Center(
                child: Text('Error: Invoice data not provided'),
              ),
            );
          }
          return GeneratePdfScreen(invoice: invoice);
        },
      ),

      // Send Invoice Route
      GoRoute(
        path: '/invoice/:id/send-invoice',
        name: 'send-invoice',
        builder: (context, state) {
          final invoice = state.extra as dynamic;
          if (invoice == null) {
            return const Scaffold(
              body: Center(
                child: Text('Error: Invoice data not provided'),
              ),
            );
          }
          return SendInvoiceScreen(invoice: invoice);
        },
      ),

      // Delivery Route
      GoRoute(
        path: '/sales/delivery/:id',
        name: 'sales-delivery',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          final deliveryItem = state.extra as ReadyForDeliveryItem?;
          if (deliveryItem == null) {
            return const Scaffold(
              body: Center(
                child: Text('خطأ: لم يتم تحميل بيانات التسليم'),
              ),
            );
          }
          return DeliveryScreen(
            workOrderId: int.tryParse(workOrderId) ?? 0,
            deliveryItem: deliveryItem,
          );
        },
      ),

      // Sales Review Screen Route
      GoRoute(
        path: '/sales/review/:inspectionId',
        name: 'sales-review',
        builder: (context, state) {
          final inspectionId = state.pathParameters['inspectionId'] ?? '0';
          return SalesReviewScreen(
            inspectionId: int.tryParse(inspectionId) ?? 0,
          );
        },
      ),

      // Engineer Task Execution Screen Route
      GoRoute(
        path: '/engineer/tasks/:taskId',
        name: 'engineer-task-execution',
        builder: (context, state) {
          final taskId = state.pathParameters['taskId'] ?? '';
          return EngineerTaskExecutionScreen(taskId: taskId);
        },
      ),

      // Supervisor Final Inspection Review Route
      GoRoute(
        path: '/supervisor/inspection-review/:workOrderId',
        name: 'supervisor-inspection-review',
        builder: (context, state) {
          final workOrderId = state.pathParameters['workOrderId'] ?? '';
          return supervisor_final_inspection.FinalInspectionScreen(
            workOrderId: workOrderId,
          );
        },
      ),

      // Customer Dashboard Route
      GoRoute(
        path: '/customer/dashboard',
        name: 'customer-dashboard',
        builder: (context, state) => const CustomerDashboardPage(),
      ),

      // Customer Invoice Route
      GoRoute(
        path: '/customer/invoice/:id',
        name: 'customer-invoice',
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '0';
          final invoice = state.extra as dynamic;
          return CustomerInvoiceScreen(
            orderId: int.tryParse(orderId) ?? 0,
            invoiceExtra: invoice,
          );
        },
      ),

      // Customer History Route
      GoRoute(
        path: '/customer/history',
        name: 'customer-history',
        builder: (context, state) => const CustomerHistoryScreen(),
      ),

      // Customer Chat Route
      GoRoute(
        path: '/customer/chat/:id',
        name: 'customer-chat',
        builder: (context, state) {
          final orderId = state.pathParameters['id'] ?? '0';
          return CustomerChatScreen(
            orderId: int.tryParse(orderId) ?? 0,
          );
        },
      ),

      // Quality Check Route
      GoRoute(
        path: '/quality-check',
        name: 'quality-check',
        builder: (context, state) {
          final workOrderNumber =
              state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return QualityCheckPage(workOrderNumber: workOrderNumber);
        },
      ),

      // Advanced Work Order Route
      GoRoute(
        path: '/work-order-advanced',
        name: 'work-order-advanced',
        builder: (context, state) {
          final workOrderNumber =
              state.uri.queryParameters['workOrderNumber'] ?? '#WO001';
          return AdvancedWorkOrderPage(workOrderNumber: workOrderNumber);
        },
      ),

      // AI Assistant Route
      GoRoute(
        path: '/ai-assistant',
        name: 'ai-assistant',
        builder: (context, state) => const AiAssistantPage(),
      ),

      // AI Work Order Assistant Route
      GoRoute(
        path: '/ai-assistant/work-order/:id',
        name: 'ai-assistant-work-order',
        builder: (context, state) {
          final workOrderId = state.pathParameters['id'] ?? '0';
          return AiWorkOrderAssistantPage(workOrderId: workOrderId);
        },
      ),

      // Inventory Management Route
      GoRoute(
        path: '/inventory',
        name: 'inventory',
        builder: (context, state) => const InventoryManagementPage(),
      ),

      // Warranty Management Route
      GoRoute(
        path: '/warranty',
        name: 'warranty',
        builder: (context, state) => const WarrantyManagementPage(),
      ),

      // Notifications Center Route
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsCenterPage(),
      ),

      // Analytics Dashboard Route
      GoRoute(
        path: '/analytics',
        name: 'analytics',
        builder: (context, state) => const AnalyticsDashboardPage(),
      ),

      // Service History Route
      GoRoute(
        path: '/service-history',
        name: 'service-history',
        builder: (context, state) {
          final vehicleId = state.uri.queryParameters['vehicleId'];
          return ServiceHistoryPage(vehicleId: vehicleId ?? '');
        },
      ),

      // Profile Route
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),

      // User Management Routes
      GoRoute(
        path: '/users',
        name: 'users',
        builder: (context, state) => const UsersListPage(),
      ),
      GoRoute(
        path: '/users/add',
        name: 'users-add',
        builder: (context, state) => const AddUserPage(),
      ),
      GoRoute(
        path: '/users/:id',
        name: 'user-details',
        builder: (context, state) {
          final userId = state.pathParameters['id'] ?? '0';
          final user = state.extra as dynamic;
          return UserDetailsPage(userId: userId, user: user);
        },
      ),
      GoRoute(
        path: '/users/:id/edit',
        name: 'user-edit',
        builder: (context, state) {
          final userId = state.pathParameters['id'] ?? '0';
          final user = state.extra as dynamic;
          return EditUserPage(userId: userId, user: user);
        },
      ),

      // Unauthorized Route
      GoRoute(
        path: '/unauthorized',
        name: 'unauthorized',
        builder: (context, state) => const UnauthorizedPage(),
      ),
    ],

    redirect: (context, state) {
      final userSession = MockAuthRepository.currentSession;
      final role = userSession?.role;

      final isPublicRoute = state.uri.path == AppRoutes.splash ||
          state.uri.path == AppRoutes.login ||
          state.uri.path == AppRoutes.register ||
          state.uri.path == AppRoutes.otpVerification ||
          state.uri.path == AppRoutes.roleSelection;

      if (role == null && !isPublicRoute) {
        return AppRoutes.login;
      }

      if (role != null && !AuthorizationHelper.canAccessPath(role, state.uri.path)) {
        return AppRoutes.unauthorized;
      }

      if (role != null && state.uri.path == AppRoutes.splash) {
        return AppRoutes.getRoleBasedDashboard(role);
      }

      if (role != null && (state.uri.path == AppRoutes.login || state.uri.path == AppRoutes.register)) {
        return AppRoutes.getRoleBasedDashboard(role);
      }

      return null;
    },

    errorBuilder: (context, state) {
      final userSession = MockAuthRepository.currentSession;
      final role = userSession?.role;
      final redirectRoute = role != null 
          ? AppRoutes.getRoleBasedDashboard(role)
          : AppRoutes.login;

      return Scaffold(
        appBar: AppBar(
          title: const Text('خطأ في الملاحة'),
          elevation: 0,
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'الصفحة غير موجودة',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'المسار المطلوب: ${state.uri.path}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        state.error.toString(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.red.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const SizedBox(height: 32),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => context.go(redirectRoute),
                        icon: const Icon(Icons.home),
                        label: Text(role != null ? 'العودة إلى لوحة التحكم' : 'الذهاب للدخول'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: const Icon(Icons.home_outlined),
                        label: const Text('الصفحة الرئيسية'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  // Navigation helper methods
  static void goToLogin() {
    router.go('/login');
  }

  static void goToRegister() {
    router.go('/register');
  }

  static void goToHome() {
    router.go('/home');
  }

  static void goToDashboard() {
    router.go('/dashboard');
  }

  static void goToWorkOrders() {
    router.go('/work-orders');
  }

  static void goToCustomers() {
    router.go('/customers');
  }

  static void goToVehicles() {
    router.go('/vehicles');
  }

  static void goToChat() {
    router.go('/chat');
  }

  static void goToReports() {
    router.go('/reports');
  }

  static void goToSettings() {
    router.go('/settings');
  }

  static void goToInspections() {
    router.go('/inspections');
  }

  static void goToWorkOrderTasks() {
    router.go('/work-orders/tasks');
  }

  static void goToSupervisorDashboard() {
    router.go('/work-orders/supervisor');
  }

  static void goToDelivery() {
    router.go('/work-orders/delivery');
  }

  static void goToCreateQuote({
    required int inspectionId,
    required List<Map<String, dynamic>> inspectionServices,
    required Map<String, dynamic> customerInfo,
    required Map<String, dynamic> vehicleInfo,
  }) {
    router.go(
      '/quotes/create?inspectionId=$inspectionId',
      extra: {
        'inspectionServices': inspectionServices,
        'customerInfo': customerInfo,
        'vehicleInfo': vehicleInfo,
      },
    );
  }

  static void goToQuoteSignature({
    required int quoteId,
    required String quoteNumber,
    required double totalAmount,
    required List<Map<String, dynamic>> items,
  }) {
    router.go(
      '/quotes/sign?quoteId=$quoteId&quoteNumber=$quoteNumber&totalAmount=$totalAmount',
      extra: items,
    );
  }

  static void goToAiAssistant() {
    router.go('/ai-assistant');
  }

  static void goToAiAssistantWorkOrder({required String workOrderId}) {
    router.go('/ai-assistant/work-order/$workOrderId');
  }

  static void goToInventory() {
    router.go('/inventory');
  }

  static void goToWarranty() {
    router.go('/warranty');
  }

  static void goToNotifications() {
    router.go('/notifications');
  }

  static void goToAnalytics() {
    router.go('/analytics');
  }

  static void goToServiceHistory({required String vehicleId}) {
    router.go('/service-history?vehicleId=$vehicleId');
  }

  static void goToCreateInspection() {
    router.go('/inspections/new');
  }

  static void goToInitialInspection() {
    router.go('/inspections/initial');
  }

  static void goBack() {
    if (router.canPop()) {
      router.pop();
    }
  }

  static void goToRoleSelection() {
    router.go('/role-selection');
  }

  static String getRouteForRole(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return AppRoutes.adminDashboard;
      case UserRole.supervisor:
        return AppRoutes.supervisorDashboard;
      case UserRole.engineer:
        return AppRoutes.engineerDashboard;
      case UserRole.sales:
        return AppRoutes.salesDashboard;
      case UserRole.client:
        return AppRoutes.customerDashboard;
    }
  }

  static void goToDashboardByRole(UserRole role) {
    final route = getRouteForRole(role);
    router.go(route);
  }

  static void goToAdminDashboard() {
    router.go(AppRoutes.adminDashboard);
  }

  static void goToSupervisorDashboardHome() {
    router.go(AppRoutes.supervisorDashboard);
  }

  static void goToEngineerDashboard() {
    router.go(AppRoutes.engineerDashboard);
  }

  static void goToSalesDashboard() {
    router.go(AppRoutes.salesDashboard);
  }

  static void goToCustomerDashboard() {
    router.go(AppRoutes.customerDashboard);
  }
}
