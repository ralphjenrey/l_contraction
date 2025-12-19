import '../database/database_helper.dart';
import '../models/contraction.dart';

class ContractionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Contraction>> getAllContractions() async {
    return await _dbHelper.getAllContractions();
  }

  Future<int> addContraction(Contraction contraction) async {
    return await _dbHelper.insertContraction(contraction);
  }

  Future<int> updateContraction(int id, Contraction contraction) async {
    return await _dbHelper.updateContraction(id, contraction);
  }

  Future<int> deleteAllContractions() async {
    return await _dbHelper.deleteAllContractions();
  }
}
