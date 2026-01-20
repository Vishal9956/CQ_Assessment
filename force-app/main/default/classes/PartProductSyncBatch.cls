public class PartProductSyncBatch implements Database.Batchable<SObject>, Database.Stateful {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('batch called');
        return Database.getQueryLocator([SELECT Id, Name, Part_Number__c, Product__c FROM Part__c WHERE Product__c = NULL]);
    }

    public void execute(Database.BatchableContext bc, List<Part__c> partList) {

        Set<String> partNames = new Set<String>();
        Set<String> partNumbers = new Set<String>();

        for (Part__c p : partList) {
            if (p.Name != null && p.Part_Number__c != null) {
                partNames.add(p.Name);
                partNumbers.add(p.Part_Number__c);
            }
        }

        Map<String, Product2> productKeyMap = new Map<String, Product2>();
		
        if(!partNames.isEmpty() || !partNumbers.isEmpty()){
            for(Product2 productRecord : [Select Id, Name, ProductCode from Product2 Where IsActive = true AND Name IN: partNames AND ProductCode IN: partNumbers])
			{
                if (productRecord.Name != null && productRecord.ProductCode != null) {
                    String key = productRecord.Name + '-' + productRecord.ProductCode;
                    productKeyMap.put(key, productRecord);
                }
            }
        }

        List<Product2> productsToInsert = new List<Product2>();
        List<Part__c> partsToUpdate = new List<Part__c>();

        for (Part__c part : partList) {
            if (part.Name == null || part.Part_Number__c == null){
                continue;
            } 
            String key = part.Name + '-' + part.Part_Number__c;

            if (productKeyMap.containsKey(key)) {
                part.Product__c = productKeyMap.get(key)?.Id;
                partsToUpdate.add(part);
            } else {
                Product2 newProd = new Product2(Name = part.Name, ProductCode = part.Part_Number__c, IsActive = true);
                productsToInsert.add(newProd);
                productKeyMap.put(key, newProd);
            }
        }

        if (!productsToInsert.isEmpty()) {
            insert productsToInsert;
        }
        for (Part__c part : partList) {
            if (part.Product__c == null) {
                String key = part.Name + '-' + part.Part_Number__c;
                if (productKeyMap.containsKey(key)) {
                    part.Product__c = productKeyMap.get(key).Id;
                    partsToUpdate.add(part);
                }
            }
        }

        if (!partsToUpdate.isEmpty()) {
            update partsToUpdate;
        }
    }

    public void finish(Database.BatchableContext bc) {
    }
}