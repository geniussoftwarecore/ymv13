import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/inspection_models_extended.dart';

class InspectionDraftService {
  static const String _draftsKey = 'inspection_drafts';
  static const String _lastDraftKey = 'last_inspection_draft_id';

  final SharedPreferences _prefs;

  InspectionDraftService(this._prefs);

  Future<void> saveDraft(InspectionDraft draft) async {
    try {
      final drafts = await getAllDrafts();
      final existingIndex =
          drafts.indexWhere((d) => d.draftId == draft.draftId);

      if (existingIndex >= 0) {
        drafts[existingIndex] = draft;
      } else {
        drafts.add(draft);
      }

      final jsonList =
          drafts.map((d) => jsonEncode(d.toJson())).toList();
      await _prefs.setStringList(_draftsKey, jsonList);
      await _prefs.setString(_lastDraftKey, draft.draftId);
    } catch (e) {
      rethrow;
    }
  }

  Future<InspectionDraft?> getDraft(String draftId) async {
    try {
      final jsonList = _prefs.getStringList(_draftsKey) ?? [];
      for (final jsonStr in jsonList) {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        if (json['draft_id'] == draftId) {
          return InspectionDraft.fromJson(json);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<InspectionDraft?> getLastDraft() async {
    try {
      final lastDraftId = _prefs.getString(_lastDraftKey);
      if (lastDraftId != null) {
        return getDraft(lastDraftId);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<InspectionDraft>> getAllDrafts() async {
    try {
      final jsonList = _prefs.getStringList(_draftsKey) ?? [];
      return jsonList
          .map((jsonStr) =>
              InspectionDraft.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>))
          .where((d) => !d.isSubmitted)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteDraft(String draftId) async {
    try {
      final drafts = await getAllDrafts();
      drafts.removeWhere((d) => d.draftId == draftId);
      final jsonList =
          drafts.map((d) => jsonEncode(d.toJson())).toList();
      await _prefs.setStringList(_draftsKey, jsonList);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearAllDrafts() async {
    try {
      await _prefs.remove(_draftsKey);
      await _prefs.remove(_lastDraftKey);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markDraftAsSubmitted(String draftId) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final submittedDraft = InspectionDraft(
          id: draft.id,
          draftId: draft.draftId,
          customerId: draft.customerId,
          customerName: draft.customerName,
          customerPhone: draft.customerPhone,
          customerSecondaryPhone: draft.customerSecondaryPhone,
          customerEmail: draft.customerEmail,
          customerNotes: draft.customerNotes,
          vehiclePlate: draft.vehiclePlate,
          vehicleVin: draft.vehicleVin,
          vehicleMake: draft.vehicleMake,
          vehicleModel: draft.vehicleModel,
          vehicleYear: draft.vehicleYear,
          vehicleColor: draft.vehicleColor,
          vehicleMileage: draft.vehicleMileage,
          problems: draft.problems,
          services: draft.services,
          isSubmitted: true,
          createdAt: draft.createdAt,
          updatedAt: DateTime.now(),
        );
        await saveDraft(submittedDraft);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getDraftCount() async {
    try {
      final drafts = await getAllDrafts();
      return drafts.length;
    } catch (e) {
      return 0;
    }
  }

  Future<void> addProblem(String draftId, InspectionProblem problem) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final problems = [...draft.problems, problem];
        await saveDraft(draft.copyWith(problems: problems));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProblem(String draftId, InspectionProblem problem) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final problems = draft.problems
            .map((p) => p.id == problem.id ? problem : p)
            .toList();
        await saveDraft(draft.copyWith(problems: problems));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeProblem(String draftId, String problemId) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final problems = draft.problems.where((p) => p.id != problemId).toList();
        await saveDraft(draft.copyWith(problems: problems));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addService(String draftId, ProposedService service) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final services = [...draft.services, service];
        await saveDraft(draft.copyWith(services: services));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateService(String draftId, ProposedService service) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final services = draft.services
            .map((s) => s.id == service.id ? service : s)
            .toList();
        await saveDraft(draft.copyWith(services: services));
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeService(String draftId, String serviceId) async {
    try {
      final draft = await getDraft(draftId);
      if (draft != null) {
        final services =
            draft.services.where((s) => s.id != serviceId).toList();
        await saveDraft(draft.copyWith(services: services));
      }
    } catch (e) {
      rethrow;
    }
  }
}
