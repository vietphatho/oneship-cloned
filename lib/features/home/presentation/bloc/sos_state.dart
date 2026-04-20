import 'dart:io';

import 'package:oneship_mobile/core/base/resource.dart';

abstract class SosState {
  const SosState();
}

class SosInitState extends SosState {
  const SosInitState();
}

class SosPhotosChangedState extends SosState {
  final List<File> files;

  const SosPhotosChangedState(this.files);
}

class SosRaisedTicketState extends SosState {
  final Resource resource;

  const SosRaisedTicketState(this.resource);
}

class SosErrorState extends SosState {
  final String message;

  SosErrorState(this.message);
}
