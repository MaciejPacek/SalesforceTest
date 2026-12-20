public with sharing class ProductController {

    @AuraEnabled(cacheable=true)
    public static List<Product__c> getActiveProducts() {
        try {
            return ProductSelector.selectActive();
        } catch (Exception e) {
            throw new AuraHandledException('Unable to load products: ' + e.getMessage());
        }
    }
}
