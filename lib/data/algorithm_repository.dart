import '../domain/models.dart';

class AlgorithmRepository {
  List<AlgorithmMeta> getAllAlgorithms() => AlgorithmRegistry.all;
  AlgorithmMeta getAlgorithmById(AlgorithmId id) => AlgorithmRegistry.getById(id);
  List<AlgorithmMeta> getAlgorithmsByCategory(AlgorithmCategory c) =>
      AlgorithmRegistry.getByCategory(c);
}
