import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/inspection_models_extended.dart';
import '../../data/services/inspection_draft_service.dart';

final sharedPreferencesProvider =
    FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final inspectionDraftServiceProvider =
    FutureProvider<InspectionDraftService>((ref) async {
  final prefs = await ref.watch(sharedPreferencesProvider.future);
  return InspectionDraftService(prefs);
});

final currentInspectionDraftProvider =
    StateNotifierProvider<CurrentDraftNotifier, InspectionDraft?>((ref) {
  return CurrentDraftNotifier(ref);
});

class CurrentDraftNotifier extends StateNotifier<InspectionDraft?> {
  final Ref ref;

  CurrentDraftNotifier(this.ref) : super(null) {
    _initializeDraft();
  }

  Future<void> _initializeDraft() async {
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      final lastDraft = await draftService.getLastDraft();
      state = lastDraft;
    } catch (e) {
      state = null;
    }
  }

  Future<void> saveDraft(InspectionDraft draft) async {
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.saveDraft(draft);
      state = draft;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addProblem(InspectionProblem problem) async {
    if (state == null) return;
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.addProblem(state!.draftId, problem);
      final updatedDraft =
          await draftService.getDraft(state!.draftId);
      if (updatedDraft != null) {
        state = updatedDraft;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeProblem(String problemId) async {
    if (state == null) return;
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.removeProblem(state!.draftId, problemId);
      final updatedDraft =
          await draftService.getDraft(state!.draftId);
      if (updatedDraft != null) {
        state = updatedDraft;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addService(ProposedService service) async {
    if (state == null) return;
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.addService(state!.draftId, service);
      final updatedDraft =
          await draftService.getDraft(state!.draftId);
      if (updatedDraft != null) {
        state = updatedDraft;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeService(String serviceId) async {
    if (state == null) return;
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.removeService(state!.draftId, serviceId);
      final updatedDraft =
          await draftService.getDraft(state!.draftId);
      if (updatedDraft != null) {
        state = updatedDraft;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearDraft() async {
    if (state == null) return;
    try {
      final draftService =
          await ref.read(inspectionDraftServiceProvider.future);
      await draftService.deleteDraft(state!.draftId);
      state = null;
    } catch (e) {
      rethrow;
    }
  }
}
