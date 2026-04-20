abstract class PickupOrderImagesEvent {
  const PickupOrderImagesEvent();
}

class PickupOrderImagesAddEvent extends PickupOrderImagesEvent {
  final String path;

  PickupOrderImagesAddEvent(this.path);
}

class PickupOrderImagesRemoveEvent extends PickupOrderImagesEvent {
  final String path;

  PickupOrderImagesRemoveEvent(this.path);
}
