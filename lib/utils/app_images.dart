class AppImages {
  static const String sky = 'assets/images/sky.png';
  static const String skyWhite = 'assets/images/sky_white.png';
  static const String garden = 'assets/images/garden.png';
  // Tree stages (from tree_with_no_soil folder)
  static const String decorTreeStage1 =
      'assets/images/decor_items/tree_with_no_soil/tree_stage1.png';
  static const String decorTreeStage2 =
      'assets/images/decor_items/tree_with_no_soil/tree_stage2.png';
  static const String decorTreeStage3 =
      'assets/images/decor_items/tree_with_no_soil/tree_stage3.png';
  // Tree with apples (shown in unlock page)
  static const String decorTreeWithApples =
      'assets/images/decor_items/tree_with_apples.png';
  // Apple images (appear progressively on tree after stage 3)
  static const String decorApple1 =
      'assets/images/decor_items/tree_with_no_soil/apple1.png';
  static const String decorApple2 =
      'assets/images/decor_items/tree_with_no_soil/apple2.png';
  static const String decorApple3 =
      'assets/images/decor_items/tree_with_no_soil/apple3.png';
  static const String decorButterflyBush = 'assets/images/decor_items/bush.png';

  // Individual butterfly assets that appear on the bush progressively (15 → 30 entries)
  static const String decorButterfly1 =
      'assets/images/decor_items/butterflies/butterfly1.png';
  static const String decorButterfly2 =
      'assets/images/decor_items/butterflies/butterfly2.png';
  static const String decorButterfly3 =
      'assets/images/decor_items/butterflies/butterfly3.png';
  static const String decorButterfly4 =
      'assets/images/decor_items/butterflies/butterfly4.png';
  static const String decorButterfly5 =
      'assets/images/decor_items/butterflies/butterfly5.png';
  static const String decorButterfly6 =
      'assets/images/decor_items/butterflies/butterfly6.png';

  static const List<String> decorButterflies = [
    decorButterfly1,
    decorButterfly2,
    decorButterfly3,
    decorButterfly4,
    decorButterfly5,
    decorButterfly6,
  ];

  static const String decorBench = 'assets/images/decor_items/bench.png';
  static const String decorSignBoard =
      'assets/images/decor_items/sign_board.png';
  static const String onboarding1 =
      'assets/images/onboarding/welcome_to_gratitude_garden.png';
  static const String onboarding2 =
      'assets/images/onboarding/attach_flowers.png';
  static const String onboarding3 =
      'assets/images/onboarding/share_with_friends.png';
  static const String unlockedFlower1 =
      'assets/images/unlocked_flowers/rose.png';
  static const String unlockedFlower2 =
      'assets/images/unlocked_flowers/daffodil.png';
  static const String unlockedFlower3 =
      'assets/images/unlocked_flowers/crocus.png';
  static const String unlockedFlower4 =
      'assets/images/unlocked_flowers/forget_me_not.png';
  static const String unlockedFlower5 =
      'assets/images/unlocked_flowers/daisy.png';
  static const String unlockedFlower6 =
      'assets/images/unlocked_flowers/poppy.png';
  // Updated ordering to match visual sequence: 7=Forget Me Not, 8=Lilly, 9=Delphinium, 10=Sunflower
  static const String unlockedFlower7 =
      'assets/images/unlocked_flowers/petunia.png';
  static const String unlockedFlower8 =
      'assets/images/unlocked_flowers/lilly.png';
  static const String unlockedFlower9 =
      'assets/images/unlocked_flowers/delphinium.png';
  static const String unlockedFlower10 =
      'assets/images/unlocked_flowers/sun-flower.png';

  static const String flowerPetalsFalling =
      'assets/animations/flower_petals_falling.gif';

  // Modular avatar part paths
  static String getSkinPath(int index) {
    return 'assets/images/avatar_modular/skins/skin$index.png';
  }

  static String getEyesPath(int index) {
    return 'assets/images/avatar_modular/eyes/eye$index.png';
  }

  static String getHairPath(int index) {
    return 'assets/images/avatar_modular/hairs/hair$index.png';
  }

  static String getMouthPath(int index) {
    return 'assets/images/avatar_modular/mouths/mouth$index.png';
  }

  static String getShirtPath(int index) {
    return 'assets/images/avatar_modular/shirts/shirt$index.png';
  }
}
