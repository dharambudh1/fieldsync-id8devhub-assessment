import '../../domain/entities/visit.dart';

/// Tracks initial form values on [LogVisitController] so `PopScope` can
/// detect unsaved edits or photo changes before leaving the screen.
class VisitFormBaseline {
  String shop = '';
  String note = '';
  int photoCount = 0;
  String outcomeName = '';

  void capture(Visit visit) {
    shop = visit.shopName;
    note = visit.note;
    photoCount = visit.photoCount;
    outcomeName = visit.outcome.name;
  }

  bool isDirty({
    required String currentShop,
    required String currentNote,
    required int currentPhotoCount,
    required String currentOutcomeName,
  }) =>
      currentShop.trim() != shop ||
      currentNote.trim() != note ||
      currentPhotoCount != photoCount ||
      currentOutcomeName != outcomeName;
}
