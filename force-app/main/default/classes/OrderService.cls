public with sharing class OrderService {

    /**
     * Sums Quantity__c * Unit_Price__c over the given items.
     * Items with a missing quantity or price are ignored.
     */
    public static Decimal calculateTotal(List<Order_Item__c> items) {
        Decimal total = 0;
        if (items == null) {
            return total;
        }
        for (Order_Item__c item : items) {
            if (item.Quantity__c != null && item.Unit_Price__c != null) {
                total += item.Quantity__c * item.Unit_Price__c;
            }
        }
        return total;
    }

    /**
     * Discount rules:
     *  - 5% for totals above 500
     *  - 10% for totals above 1000
     *  - additional 2% for orders with more than 10 items
     */
    public static Decimal getDiscountPercent(Decimal total, Integer itemCount) {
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

    /**
     * Recalculates Total_Amount__c and Item_Count__c for the given orders.
     * Orders that no longer exist (for example deleted in the same transaction) are skipped.
     */
    public static void recalculateTotals(Set<Id> orderIds) {
        if (orderIds == null || orderIds.isEmpty()) {
            return;
        }
        Map<Id, List<Order_Item__c>> itemsByOrder = new Map<Id, List<Order_Item__c>>();
        for (Order_Item__c item : OrderSelector.selectItemsByOrderIds(orderIds)) {
            if (!itemsByOrder.containsKey(item.Order__c)) {
                itemsByOrder.put(item.Order__c, new List<Order_Item__c>());
            }
            itemsByOrder.get(item.Order__c).add(item);
        }

        List<Order__c> ordersToUpdate = new List<Order__c>();
        for (Order__c order : OrderSelector.selectByIds(orderIds)) {
            List<Order_Item__c> items = itemsByOrder.containsKey(order.Id)
                ? itemsByOrder.get(order.Id)
                : new List<Order_Item__c>();
            ordersToUpdate.add(new Order__c(
                Id = order.Id,
                Total_Amount__c = calculateTotal(items),
                Item_Count__c = items.size()
            ));
        }
        if (!ordersToUpdate.isEmpty()) {
            update ordersToUpdate;
        }
    }
}
