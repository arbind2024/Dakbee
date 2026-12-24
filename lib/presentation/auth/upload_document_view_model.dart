import '../../core/helper/app_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/base_view_model.dart';

class UploadDocumentViewModel extends BaseViewModel {
  String userName = 'User';
  String documentTitle = 'Document';
  String documentId = '';
  bool frontUploaded = false;
  bool backUploaded = true;

  void init({
    required String userName,
    required String documentTitle,
    required String documentId,
  }) {
    this.userName = userName;
    this.documentTitle = documentTitle;
    this.documentId = documentId;
  }

  void toggleFront() {
    frontUploaded = !frontUploaded;
    notifyListeners();
  }

  void toggleBack() {
    backUploaded = !backUploaded;
    notifyListeners();
  }

  Future<void> continueValidation() async {
    if (!frontUploaded) {
      AppHelper.showSnackBar(
        message: 'Please upload front side of the document',
        isError: true,
      );
      return;
    }
    setBusy(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      AppHelper.showSnackBar(message: '$documentTitle submitted for review');
      RoutingHelper.pop();
    } finally {
      setBusy(false);
    }
  }
}
