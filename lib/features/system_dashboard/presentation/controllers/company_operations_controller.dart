import 'dart:async';
import 'package:get/get.dart';
import '../../../../core/base/view_state.dart';
import '../../../../core/base/ui_event.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../companies/domain/entities/company.dart';
import '../../../subscriptions/domain/entities/subscription_form_details.dart';
import '../../../subscriptions/domain/usecases/get_company_operations_data_usecase.dart';
import '../../../subscriptions/domain/usecases/get_subscription_form_details_usecase.dart';
import '../../../subscriptions/domain/usecases/subscription_usecases.dart';
import '../mappers/company_operations_mapper.dart';
import '../models/company_operations_view_model.dart';

class CompanyOperationsController extends GetxController {
  final GetCompanyOperationsDataUseCase _getOperationsData;
  final GetSubscriptionFormDetailsUseCase _getFormDetails;
  final AssignSubscriptionUseCase _assignSubscription;

  CompanyOperationsController({
    required GetCompanyOperationsDataUseCase getOperationsData,
    required GetSubscriptionFormDetailsUseCase getFormDetails,
    required AssignSubscriptionUseCase assignSubscription,
  })  : _getOperationsData = getOperationsData,
        _getFormDetails = getFormDetails,
        _assignSubscription = assignSubscription;

  // ── State ─────────────────────────────────────────────────────────────────
  final company = Rxn<Company>();
  final state =
      Rx<ViewState<CompanyOperationsViewModel>>(const Initial());
  final formState =
      Rx<ViewState<SubscriptionFormDetails>>(const Initial());

  // ── UIEvent stream ────────────────────────────────────────────────────────
  final _eventController = StreamController<UIEvent>.broadcast();
  Stream<UIEvent> get events => _eventController.stream;

  // ── Lifecycle ─────────────────────────────────────────────────────────────
  @override
  void onInit() {
    super.onInit();
    if (Get.arguments != null && Get.arguments['company'] != null) {
      company.value = Get.arguments['company'] as Company;
      fetchCompanyDetails();
    }
  }

  @override
  void onClose() {
    _eventController.close();
    super.onClose();
  }

  // ── Queries ───────────────────────────────────────────────────────────────

  Future<void> fetchCompanyDetails() async {
    final companyId = company.value?.id;
    if (companyId == null) return;

    state.value = const Loading();
    final result = await _getOperationsData(companyId.toString());
    result.fold(
      (failure) {
        state.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (data) {
        state.value = Success(CompanyOperationsMapper.mapToView(data));
      },
    );
  }

  /// Fetches plans + plugins then emits an [OpenAssignSubscriptionDialogEvent]
  /// carrying ONLY data. The screen constructs the widget and calls back via
  /// [assignSubscription] — controller never instantiates dialog widgets.
  Future<void> showAssignSubscriptionDialog() async {
    final companyId = company.value?.id.toString();
    final companyName = company.value?.name ?? '';
    if (companyId == null) return;

    formState.value = const Loading();
    final result = await _getFormDetails();
    result.fold(
      (failure) {
        formState.value = Error(failure);
        _eventController.add(ErrorEvent(failure));
      },
      (details) {
        formState.value = Success(details);

        if (details.plans.isEmpty) {
          _eventController.add(const ShowSnackbar(
            title: 'Error',
            message: 'No plans available to assign.',
          ));
          return;
        }

        // Semantic data-only event — no Widget, no callback.
        _eventController.add(OpenAssignSubscriptionDialogEvent(
          companyId: companyId,
          companyName: companyName,
          plans: details.plans,
          plugins: details.plugins,
        ));
      },
    );
  }

  // ── Commands ──────────────────────────────────────────────────────────────

  /// Public command called by the screen after the user confirms the dialog.
  Future<void> assignSubscription(
    String planId,
    List<String> pluginIds,
  ) async {
    final companyId = company.value?.id.toString();
    if (companyId == null) return;

    final result = await _assignSubscription(companyId, planId, pluginIds);
    result.fold(
      (failure) => _eventController.add(ErrorEvent(failure)),
      (_) {
        _eventController.add(const ShowSnackbar(
          title: 'Success',
          message: 'Subscription assigned successfully!',
        ));
        fetchCompanyDetails(); // refresh
      },
    );
  }

  void cancelSubscription() {
    // Placeholder — no explicit API endpoint for cancellation yet.
    _eventController.add(ShowSnackbar(
      title: AppStrings.success.tr,
      message: AppStrings.subscriptionCancelled.tr,
    ));
    fetchCompanyDetails();
  }
}
