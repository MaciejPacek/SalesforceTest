public with sharing class ProductSelector {

    public static List<Product__c> selectActive() {
        return [
            SELECT Id, Name, SKU__c, Unit_Price__c, Stock_Quantity__c, Category__c
            FROM Product__c
            WHERE Active__c = true
            ORDER BY Name
        ];
    }

    public static List<Product__c> selectBySkus(Set<String> skus) {
        return [
            SELECT Id, Name, SKU__c, Unit_Price__c, Stock_Quantity__c, Active__c
            FROM Product__c
            WHERE SKU__c IN :skus
        ];
    }
}
