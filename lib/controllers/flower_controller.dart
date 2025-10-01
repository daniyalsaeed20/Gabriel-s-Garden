import 'package:get/get.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class FlowerController extends GetxController {
  static final List<FlowerModel> flowers = [
    FlowerModel(
      name: 'Hibiscus',
      description:
          'Its large, showy flowers only last for one day, but the plant produces new buds continuously throughout its long blooming season.',
      imageUrl: AppImages.flower1,
    ),
    FlowerModel(
      name: 'Coreopsis',
      description: 'idual flowers, ropism).',
      imageUrl: AppImages.flower2,
    ),
    FlowerModel(
      name: 'Spiderwort',
      description:
          'Its beautiful flowers are irresistible to pollinators and are known for attracting hummingbirds and butterflies.',
      imageUrl: AppImages.flower3,
    ),
    FlowerModel(
      name: 'Apple Blossom White',
      description: 'a',
      imageUrl: AppImages.flower4,
    ),
    FlowerModel(
      name: 'Tiger Lily',
      description: 'a',
      imageUrl: AppImages.flower5,
    ),
    FlowerModel(
      name: 'Dahlia (Magenta-Purple)',
      description: 'a',
      imageUrl: AppImages.flower6,
    ),
    FlowerModel(
      name: 'Gerbera Daisy',
      description: 'a',
      imageUrl: AppImages.flower7,
    ),
    FlowerModel(name: 'Dahlia', description: 'a', imageUrl: AppImages.flower8),
    FlowerModel(name: 'Zinnia', description: 'a', imageUrl: AppImages.flower9),
    FlowerModel(
      name: 'Cherry Blossom',
      description: 'a',
      imageUrl: AppImages.flower10,
    ),
  ];

  FlowerModel selectedFlower = flowers.first;

  void selectFlower(FlowerModel flower) {
    selectedFlower = flower;
    update();
  }
}
