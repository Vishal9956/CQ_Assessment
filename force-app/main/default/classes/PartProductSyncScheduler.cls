public class PartProductSyncScheduler implements Schedulable {

    public void execute(SchedulableContext sc) {
        if (!isAuthorizedUser()) {
            return;
        }
        Database.executeBatch(new PartProductSyncBatch(), 200);
    }

    @TestVisible
    private Boolean isAuthorizedUser() {
       	User u = [
            SELECT Id, Profile.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

        if (u?.Profile?.Name != 'System Administrator') {
            return false;
        }

        List<PermissionSetAssignment> psaList = [SELECT Id FROM PermissionSetAssignment WHERE AssigneeId = :u.Id AND PermissionSet.Name = 'CQ_Product_Admin' LIMIT 1];
        return !psaList.isEmpty();
    }
}