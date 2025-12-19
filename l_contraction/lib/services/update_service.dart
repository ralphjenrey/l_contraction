import 'package:in_app_update/in_app_update.dart';

class UpdateService {
  static Future<void> checkForUpdate() async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();

      if (updateInfo.updateAvailability == UpdateAvailability.updateAvailable) {
        // Check update priority
        final isImmediate = updateInfo.immediateUpdateAllowed;
        final isFlexible = updateInfo.flexibleUpdateAllowed;

        // Determine if it's a major/minor update (force) or patch (flexible)
        // For major/minor updates: use immediate update
        // For patches: use flexible update
        
        if (isImmediate && _shouldForceUpdate(updateInfo)) {
          // Force immediate update for major/minor versions
          await InAppUpdate.performImmediateUpdate();
        } else if (isFlexible) {
          // Flexible update for patches
          await InAppUpdate.startFlexibleUpdate();
          
          // Listen for flexible update state
          InAppUpdate.completeFlexibleUpdate().then((_) {
            // Update completed
          });
        }
      }
    } catch (e) {
      // Handle error silently or log it
      print('Update check failed: $e');
    }
  }

  static bool _shouldForceUpdate(AppUpdateInfo updateInfo) {
    // Force update if:
    // 1. Update priority is high (>= 4) - indicates major/minor update
    // 2. Or staleness days is high (>= 30 days)
    final priority = updateInfo.updatePriority;
    final staleness = updateInfo.clientVersionStalenessDays ?? 0;
    
    // Priority levels: 0-5
    // 0-1: patches (flexible)
    // 2-3: minor updates (can be flexible but recommended immediate)
    // 4-5: major updates (force immediate)
    return priority >= 3 || staleness >= 30;
  }

  static Future<void> checkFlexibleUpdateStatus() async {
    try {
      final updateInfo = await InAppUpdate.checkForUpdate();
      
      if (updateInfo.updateAvailability == UpdateAvailability.developerTriggeredUpdateInProgress) {
        // An update is already in progress
        await InAppUpdate.completeFlexibleUpdate();
      }
    } catch (e) {
      print('Flexible update status check failed: $e');
    }
  }
}
