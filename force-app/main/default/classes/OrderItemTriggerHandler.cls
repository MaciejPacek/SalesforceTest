public with sharing class OrderItemTriggerHandler {

    public static void afterInsert(List<Order_Item__c> newItems) {
        OrderService.recalculateTotals(collectOrderIds(newItems));
    }

    public static void afterUpdate(List<Order_Item__c> newItems, Map<Id, Order_Item__c> oldItemsById) {
        Set<Id> orderIds = new Set<Id>();
        for (Order_Item__c item : newItems) {
            Order_Item__c oldItem = oldItemsById.get(item.Id);
            if (item.Quantity__c != oldItem.Quantity__c || item.Unit_Price__c != oldItem.Unit_Price__c) {
                orderIds.add(item.Order__c);
            }
        }
        OrderService.recalculateTotals(orderIds);
    }

    public static void afterDelete(List<Order_Item__c> oldItems) {
        OrderService.recalculateTotals(collectOrderIds(oldItems));
    }

    public static void afterUndelete(List<Order_Item__c> restoredItems) {
        OrderService.recalculateTotals(collectOrderIds(restoredItems));
    }

    private static Set<Id> collectOrderIds(List<Order_Item__c> items) {
        Set<Id> orderIds = new Set<Id>();
        for (Order_Item__c item : items) {
            orderIds.add(item.Order__c);
        }
        return orderIds;
    }
}
