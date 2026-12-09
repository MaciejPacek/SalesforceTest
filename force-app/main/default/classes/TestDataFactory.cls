@IsTest
public class TestDataFactory {

    public static List<Order__c> createOrders(Integer count, Boolean doInsert) {
        List<Order__c> orders = new List<Order__c>();
        for (Integer i = 0; i < count; i++) {
            orders.add(new Order__c(
                Status__c = 'Draft',
                Shipping_Address__c = (i + 1) + ' Test Street, Warsaw',
                Total_Amount__c = 0,
                Item_Count__c = 0
            ));
        }
        if (doInsert) {
            insert orders;
        }
        return orders;
    }

    public static List<Order_Item__c> createItems(
        Id orderId, Integer count, Decimal quantity, Decimal unitPrice, Boolean doInsert
    ) {
        List<Order_Item__c> items = new List<Order_Item__c>();
        for (Integer i = 0; i < count; i++) {
            items.add(new Order_Item__c(
                Order__c = orderId,
                SKU__c = 'SKU-' + (i + 1),
                Quantity__c = quantity,
                Unit_Price__c = unitPrice
            ));
        }
        if (doInsert) {
            insert items;
        }
        return items;
    }
}
