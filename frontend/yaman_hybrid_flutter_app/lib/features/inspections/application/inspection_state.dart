import '../domain/entities/inspection_entity.dart';

abstract class InspectionState {
  const InspectionState();
}

class InspectionInitial extends InspectionState {
  const InspectionInitial();
}

class InspectionLoading extends InspectionState {
  const InspectionLoading();
}

class InspectionListLoaded extends InspectionState {
  final List<InspectionEntity> inspections;

  const InspectionListLoaded(this.inspections);
}

class InspectionDetailLoaded extends InspectionState {
  final InspectionEntity inspection;

  const InspectionDetailLoaded(this.inspection);
}

class InspectionError extends InspectionState {
  final String message;

  const InspectionError(this.message);
}

class InspectionCreating extends InspectionState {
  const InspectionCreating();
}

class InspectionCreated extends InspectionState {
  final InspectionEntity inspection;

  const InspectionCreated(this.inspection);
}
