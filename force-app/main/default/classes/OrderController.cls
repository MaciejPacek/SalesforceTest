public with sharing class OrderController {

    @AuraEnabled(cacheable=true)
    public static List<Order__c> getOrders() {
        try {
            return OrderSelector.selectRecent(50);
        } catch (Exception e) {
            throw new AuraHandledException('Unable to load orders: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Decimal previewDiscount(Decimal total, Integer itemCount) {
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
