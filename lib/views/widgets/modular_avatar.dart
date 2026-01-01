import 'package:flutter/material.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class ModularAvatar extends StatelessWidget {
  final Map<String, int> avatarConfig;
  final double? size;
  final BoxFit fit;

  const ModularAvatar({
    Key? key,
    required this.avatarConfig,
    this.size,
    this.fit = BoxFit.contain,
  }) : super(key: key);

  // Factory constructor to create from UserModel
  factory ModularAvatar.fromUser(
    UserModel user, {
    double? size,
    BoxFit fit = BoxFit.contain,
  }) {
    return ModularAvatar(
      avatarConfig: user.getAvatarConfig(),
      size: size,
      fit: fit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = avatarConfig;

    // Get paths for each part
    final skinPath = AppImages.getSkinPath(config['skin'] ?? 1);
    final shirtPath = AppImages.getShirtPath(
      config['shirt'] ?? 1,
    ); // Currently disabled
    final eyesPath = AppImages.getEyesPath(config['eyes'] ?? 1);
    final hairPath = AppImages.getHairPath(config['hair'] ?? 1);
    final mouthPath = AppImages.getMouthPath(config['mouth'] ?? 1);
    // Calculate size ratio relative to 220 (base size where everything looks perfect)
    // Returns 1.0 for size 220, 0.36 for size 80, etc.
    final sizeInPercentOf220 = size != null ? size! / 220.0 : 1.0;
    print("hiiiiiiiiii $sizeInPercentOf220");
    print("hiiiiiiiiii ${1.3 * sizeInPercentOf220}");
    // Stack parts in correct order with proper positioning:
    // 1. Skin (base layer with face and neck) - centered
    // 2. Shirt (on neck/body area) - centered, slightly lower
    // 3. Eyes (on face, upper-middle area) - centered horizontally, slightly above center vertically
    // 4. Mouth (on face, lower-middle area) - centered horizontally, slightly below center vertically
    // 5. Hair (on top of head) - centered horizontally, at the top

    Widget avatarStack = Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        // Skin (base layer with face and neck) - full size, centered
        Positioned.fill(
          child: Align(
            alignment: Alignment(0, -0.25),
            child: Image.asset(
              scale: 1.3 / sizeInPercentOf220,
              skinPath,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),
        // Shirt (on neck/body area) - full size, centered (covers neck area)
        Positioned.fill(
          child: Align(
            alignment: Alignment(0.03, (config['shirt']) == 2 ? 1.05 : 1.18),
            child: Image.asset(
              scale: 1.25 / sizeInPercentOf220,
              shirtPath,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),
        // Eyes (on face, upper-middle area) - positioned in upper third of face
        Positioned.fill(
          child: Align(
            alignment: Alignment(0, -0.25), // Upper third for eyes
            child: Image.asset(
              scale: 2 / sizeInPercentOf220,
              eyesPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),
        // Mouth (on face, lower-middle area) - positioned in lower third of face
        Positioned.fill(
          child: Align(
            alignment: Alignment(0, 0.17), // Lower third for mouth
            child: Image.asset(
              scale: 3.2 / sizeInPercentOf220,
              mouthPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),
        // Hair (on top of head) - positioned at the very top, covering forehead
        Positioned.fill(
          child: Align(
            // alignment: Alignment(0, 0),
            alignment: Alignment(
              (config['hair']) == 3
                  ? -0.15
                  : config['hair'] == 6
                  ? 0.12
                  : config['hair'] == 4
                  ? 0.16
                  : config['hair'] == 7
                  ? 0.2
                  : 0,
              config['hair'] == 3
                  ? -2.5
                  : config['hair'] == 6
                  ? -0.1
                  : config['hair'] == 7
                  ? -3.2
                  : 0.1,

              // -7.9,
            ), // Slightly above center to wrap around head
            // child: Transform.scale(
            //   scale: (config['hair']) == 5 ? 0.95 : 0.9,
            //   child: Image.asset(
            //     hairPath,
            //     fit: BoxFit.contain,
            //     errorBuilder: (context, error, stackTrace) => Container(),
            //   ),
            // ),
            child: Image.asset(
              scale: ((config['hair']) == 5 ? 1.1 : 1.1) / sizeInPercentOf220,
              hairPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Container(),
            ),
          ),
        ),
        // Positioned.fill(
        //     child: Align(
        //       alignment: const Alignment(
        //         -0.15,
        //         -7.9,
        //       ), // Slightly above center to wrap around head
        //       child: Transform.scale(
        //         scale: 0.93,
        //         child: Image.asset(
        //           hairPath,
        //           fit: BoxFit.contain,
        //           errorBuilder: (context, error, stackTrace) => Container(),
        //         ),
        //       ),
        //     ),
        //   ),
      ],
    );

    if (size != null) {
      return SizedBox(width: size, height: size, child: avatarStack);
    }

    return avatarStack;
  }
}
