@IsTest
public class PartProductSyncBatchTest {

    @IsTest
    static void testExistingProductIsLinked() {
        Product2 prod = new Product2(
            Name = 'Test Prod',
            ProductCode = 'TP-100',
            IsActive = true
        );
        insert prod;
        Part__c part = new Part__c(
            Name = 'Test Prod',
            Part_Number__c = 'TP-100'
        );
        insert part;

        Test.startTest();
        Database.executeBatch(new PartProductSyncBatch(), 200);
        Test.stopTest();

        Part__c updatedPart = [
            SELECT Product__c
            FROM Part__c
            WHERE Id = :part.Id
        ];
        System.assertEquals(prod.Id, updatedPart.Product__c, 'Part should be linked to existing product');
    }

    @IsTest
    static void testProductIsCreatedAndLinked() {
        Part__c part = new Part__c(
            Name = 'Mouse',
            Part_Number__c = 'MS-100'
        );
        insert part;

        Test.startTest();
        Database.executeBatch(new PartProductSyncBatch(), 200);
        Test.stopTest();

        Part__c updatedPart = [SELECT Product__c, Product__r.Name FROM Part__c WHERE Id = :part.Id];
        System.assertEquals(true, updatedPart.Product__c != null);
        System.assertEquals('Mouse', updatedPart.Product__r?.Name);
    }
}