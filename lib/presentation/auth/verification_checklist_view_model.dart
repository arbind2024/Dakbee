import '../../core/helper/auth_session_helper.dart';
import '../../core/helper/routing_helper.dart';
import '../../core/models/base_view_model.dart';
import 'upload_document_view.dart';
import 'welcome_view.dart';

enum VerificationStatus { verified, pending, actionRequired }

class VerificationItem {
  final String id;
  final String title;
  final VerificationStatus status;
  final String iconKey;

  const VerificationItem({
    required this.id,
    required this.title,
    required this.status,
    required this.iconKey,
  });
}

class VerificationChecklistViewModel extends BaseViewModel {
  String userName = 'User';

  List<VerificationItem> items = const [
    VerificationItem(
      id: 'mobile',
      title: 'Mobile Number',
      status: VerificationStatus.verified,
      iconKey: 'phone',
    ),
    VerificationItem(
      id: 'identity',
      title: 'Identity',
      status: VerificationStatus.pending,
      iconKey: 'id',
    ),
    VerificationItem(
      id: 'pan',
      title: 'PAN Card',
      status: VerificationStatus.pending,
      iconKey: 'pan',
    ),
    VerificationItem(
      id: 'dl',
      title: 'Driving License',
      status: VerificationStatus.pending,
      iconKey: 'dl',
    ),
    VerificationItem(
      id: 'rc',
      title: 'RC Document',
      status: VerificationStatus.pending,
      iconKey: 'rc',
    ),
    VerificationItem(
      id: 'bank',
      title: 'Bank Account',
      status: VerificationStatus.actionRequired,
      iconKey: 'bank',
    ),
  ];

  void init({required String userName}) {
    this.userName = userName;
  }

  void onItemAction(VerificationItem item) {
    if (item.status == VerificationStatus.verified) return;
    RoutingHelper.pushToScreen(
      screen: UploadDocumentView(
        userName: userName,
        documentTitle: item.title,
        documentId: item.id,
      ),
    );
  }

  Future<void> finishSetup() async {
    await AuthSessionHelper.markProfileCompleted();
    RoutingHelper.pushAndRemoveUntilToScreen(
      screen: WelcomeView(userName: userName),
    );
  }
}
