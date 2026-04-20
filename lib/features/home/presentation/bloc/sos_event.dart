import 'dart:io';

abstract class SosEvent {
  const SosEvent();
}

class SosTakePhotoEvent extends SosEvent {
  final String path;

  const SosTakePhotoEvent(this.path);
}

class SosRemovePhotoEvent extends SosEvent {
  final File file;

  const SosRemovePhotoEvent(this.file);
}

class SosRaiseTicketEvent extends SosEvent {
  const SosRaiseTicketEvent();
}

class SosErrorEvent extends SosEvent {
  final String message;

  SosErrorEvent(this.message);
}
