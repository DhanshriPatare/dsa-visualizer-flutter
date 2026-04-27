sealed class DataStructureOp {
  const DataStructureOp();
}

class PushOp extends DataStructureOp {
  final int value;
  const PushOp(this.value);
}

class PopOp extends DataStructureOp {
  const PopOp();
}
