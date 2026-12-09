public with sharing class OrderSelector {

    public static List<Order__c> selectByIds(Set<Id> orderIds) {
        return [
            SELECT Id, Name, Status__c, Shipping_Address__c, Total_Amount__c,
                   Discount_Percent__c, Item_Count__c
            FROM Order__c
            WHERE Id IN :orderIds
        ];
    }

    public static List<Order_Item__c> selectItemsByOrderIds(Set<Id> orderIds) {
        return [
            SELECT Id, Order__c, SKU__c, Quantity__c, Unit_Price__c
            FROM Order_Item__c
            WHERE Order__c IN :orderIds
        ];
    }

    public static List<Order__c> selectRecent(Integer maxRows) {
        return [
            SELECT Id, Name, Status__c, Shipping_Address__c, Total_Amount__c,
                   Discount_Percent__c, Item_Count__c
            FROM Order__c
            ORDER BY CreatedDate DESC
            LIMIT :maxRows
        ];
    }
}
