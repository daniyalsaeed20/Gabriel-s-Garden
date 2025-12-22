import 'package:get/get.dart';
import 'package:gratitude_garden/models/user_model.dart';

class HomeController extends GetxController {
  bool _showGratitudeForm = false;
  bool _isGardenViewMode = false;
  bool _showMyFlowers = false;
  bool _showProfile = false;
  bool _showEditAvatar = false;
  bool _showStreakView = false;
  bool _showNewFlowerUnlockedView = false;
  bool _showSharedGarden = false;
  bool _showFriendGarden = false;
  String? _friendGardenId;
  bool _showGratitudeFormForFriendsGarden = false;
  String? _friendsGardenId;
  int? _newStreakCount;
  int? _newUnlockedFlowerIndex;
  bool _showGardenJoinedView = false;
  UserModel? _joinedGardenOwner;

  bool get showGratitudeForm => _showGratitudeForm;
  bool get isGardenViewMode => _isGardenViewMode;
  bool get showFriendGarden => _showFriendGarden;
  bool get showMyFlowers => _showMyFlowers;
  bool get showProfile => _showProfile;
  bool get showEditAvatar => _showEditAvatar;
  bool get showStreakView => _showStreakView;
  bool get showNewFlowerUnlockedView => _showNewFlowerUnlockedView;
  bool get showSharedGarden => _showSharedGarden;
  String? get friendGardenId => _friendGardenId;
  bool get showGratitudeFormForFriendsGarden =>
      _showGratitudeFormForFriendsGarden;
  String? get friendsGardenId => _friendsGardenId;
  int? get newStreakCount => _newStreakCount;
  int? get newUnlockedFlowerIndex => _newUnlockedFlowerIndex;
  bool get isGardenJoinedViewShown => _showGardenJoinedView;
  String? get joinedGardenOwnerName => _joinedGardenOwner?.displayName;
  UserModel? get joinedGardenOwner => _joinedGardenOwner;

  void toggleGratitudeForm() {
    _showGratitudeForm = !_showGratitudeForm;
    update();
  }

  void setGratitudeForm(bool value) {
    _showGratitudeForm = value;
    update();
  }

  void toggleGardenViewMode() {
    _isGardenViewMode = !_isGardenViewMode;
    update();
  }

  void setGardenViewMode(bool value) {
    _isGardenViewMode = value;
    update();
  }

  void toggleFriendGardenViewMode(String? gardenId) {
    _showFriendGarden = !_showFriendGarden;
    _friendGardenId = gardenId;
    update();
  }

  void toggleShowMyFlowers() {
    _showMyFlowers = !_showMyFlowers;
    update();
  }

  void toggleShowProfile() {
    _showProfile = !_showProfile;
    update();
  }

  void toggleShowEditAvatar() {
    _showEditAvatar = !_showEditAvatar;
    update();
  }

  void openStreakView(int streakCount) {
    _showStreakView = true;
    _newStreakCount = streakCount;
    update();
  }

  void closeStreakView() {
    _showStreakView = false;
    _newStreakCount = null;
    update();
  }

  void openNewFlowerUnlockedView(int flowerIndex) {
    _showNewFlowerUnlockedView = true;
    _newUnlockedFlowerIndex = flowerIndex;
    update();
  }

  void closeNewFlowerUnlockedView() {
    _showNewFlowerUnlockedView = false;
    _newUnlockedFlowerIndex = null;
    update();
  }

  void toggleShowSharedGarden() {
    _showSharedGarden = !_showSharedGarden;
    update();
  }

  void toggleGratitudeFormForFriendsGarden(String? gardenId) {
    _showGratitudeFormForFriendsGarden = !_showGratitudeFormForFriendsGarden;
    _friendsGardenId = gardenId;
    update();
  }

  void setGratitudeFormForFriendsGarden(bool value) {
    _showGratitudeFormForFriendsGarden = value;
    if (!value) {
      _friendsGardenId = null;
    }
    update(); 
  }

  void showGardenJoinedView({String? ownerName, int? ownerAvatarIndex, UserModel? owner}) {
    _showGardenJoinedView = true;
    _joinedGardenOwner = owner ?? (ownerName != null ? UserModel(displayName: ownerName, avatarIndex: ownerAvatarIndex) : null);
    update();
  }

  void closeGardenJoinedView() {
    _showGardenJoinedView = false;
    _joinedGardenOwner = null;
    toggleShowSharedGarden();
    update();
  }
}
