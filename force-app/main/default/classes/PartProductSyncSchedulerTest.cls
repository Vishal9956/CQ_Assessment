@IsTest
public class PartProductSyncSchedulerTest {
    @testSetup
    static void setupData() {
        Profile adminProfile = [ SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1 ];
        User authorizedAdmin = new User( Alias = 'auth', Email = 'auth@test.com', EmailEncodingKey = 'UTF-8', LastName = 'Authorized', LanguageLocaleKey = 'en_US', LocaleSidKey = 'en_US', ProfileId = adminProfile.Id, TimeZoneSidKey = 'Asia/Kolkata', Username = 'auth' + System.currentTimeMillis() + '@test.com');
        User unauthorizedAdmin = new User( Alias = 'unauth', Email = 'unauth@test.com', EmailEncodingKey = 'UTF-8',LastName = 'Unauthorized', LanguageLocaleKey = 'en_US', LocaleSidKey = 'en_US', ProfileId = adminProfile.Id, TimeZoneSidKey = 'Asia/Kolkata', Username = 'unauth' + System.currentTimeMillis() + '@test.com');
        insert new List<User>{ authorizedAdmin, unauthorizedAdmin };
        PermissionSet ps = [ SELECT Id FROM PermissionSet WHERE Name = 'CQ_Product_Admin' LIMIT 1 ];
        insert new PermissionSetAssignment( AssigneeId = authorizedAdmin.Id, PermissionSetId = ps.Id); 
    }

    @IsTest
    static void testSchedulerRunsForAuthorizedUser() {
		Part__c part = new Part__c(
            Name = 'Test Prod',
            Part_Number__c = 'TP-100'
        );
        insert part;
        User authorizedAdmin = [
            SELECT Id
            FROM User
            WHERE Alias = 'auth'
            LIMIT 1
        ];
        System.runAs(authorizedAdmin) {
            Test.startTest();
            new PartProductSyncScheduler().execute(null);
            Test.stopTest();
        }

        List<Product2> products = [
            SELECT Id
            FROM Product2
            WHERE Name = 'Test Prod'
        ];
        System.assertEquals(1, products.size(), 'Product should be created for authorized user');
    }

    @IsTest
    static void testSchedulerBlockedForUnauthorizedUser() {
        Part__c part = new Part__c(Name = 'Test Prod', Part_Number__c = 'TP-100');
        insert part;
        User unauthorizedAdmin = [ SELECT Id FROM User WHERE Alias = 'unauth' LIMIT 1 ];
        System.runAs(unauthorizedAdmin) {
            Test.startTest();
            new PartProductSyncScheduler().execute(null);
            Test.stopTest();
        }

        List<Product2> products = [
            SELECT Id
            FROM Product2
            WHERE Name = 'Test Prod'
        ];

        System.assertEquals( 0, products.size(), 'Product should NOT be created for unauthorized user');
    }
}