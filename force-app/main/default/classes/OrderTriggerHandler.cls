public with sharing class OrderTriggerHandler {

    public static void beforeInsert(List<Order__c> newOrders) {
        applyDiscount(newOrders);
    }

    public static void beforeUpdate(List<Order__c> newOrders, Map<Id, Order__c> oldOrdersById) {
        applyDiscount(newOrders);
    }

    private static void applyDiscount(List<Order__c> orders) {
        for (Order__c order : orders) {
            order.Discount_Percent__c = resolveDiscount(order.Total_Amount__c, order.Item_Count__c);
        }
    }

    // Discount rules: 5% above 500, 10% above 1000, +2% when more than 10 items.
    private static Decimal resolveDiscount(Decimal total, Decimal itemCount) {
        Decimal discount = 0;
        if (total != null) {
            if (total > 1000) {
                discount = 10;
            } else if (total > 500) {
                discount = 5;
            }
        }
        if (itemCount != null && itemCount > 10) {
            discount += 2;
        }
        return discount;
    }
}
