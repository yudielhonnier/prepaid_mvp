sealed class BPOrderState {
  const BPOrderState();
}

final class BPOrderIdle extends BPOrderState {
  const BPOrderIdle();
}

final class BPOrderPlacing extends BPOrderState {
  const BPOrderPlacing();
}

final class BPOrderExtraDataRequired extends BPOrderState {
  const BPOrderExtraDataRequired();
}

final class BPOrderFailed extends BPOrderState {
  const BPOrderFailed(this.errorMessage);
  final String errorMessage;
}

final class BPOrderPlaced extends BPOrderState {
  const BPOrderPlaced();
}
