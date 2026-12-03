import '../../../../core/contracts/api_contract.dart';
import '../entities/competition_entities.dart';

/// Data port for challenges. Hidden in Kids mode; limited for minors.
abstract interface class CompetitionRepository {
  /// Only get-by-id is approved; the list needs a discover projection.
  @OperationId('get__competitions__competitionId')
  Future<CompetitionView> getCompetitions();
}
