abstract class PickupOrderImagesState {
  const PickupOrderImagesState();
}

class PickupOrderImagesChangedState extends PickupOrderImagesState {
  final List<String> pathImages;

  const PickupOrderImagesChangedState(this.pathImages);
}
