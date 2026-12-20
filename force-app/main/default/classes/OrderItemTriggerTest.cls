@IsTest
private class OrderItemTriggerTest {

    private static Order__c reloadOrder(Id orderId) {
        return [SELECT Total_Amount__c, Item_Count__c, Discount_Percent__c FROM Order__c WHERE Id = :orderId];
    }

    @IsTest
    static void insertingItemsUpdatesOrderTotalsAndDiscount() {
        Order__c order = TestDataFactory.createOrders(1, true)[0];

        Test.startTest();
        TestDataFactory.createItems(order.Id, 2, 2, 300, true);
        Test.stopTest();

        Order__c result = reloadOrder(order.Id);
        Assert.areEqual(1200, result.Total_Amount__c, 'Total should be 2 items x 2 x 300');
        Assert.areEqual(2, result.Item_Count__c, 'Two items expected');
        Assert.areEqual(10, result.Discount_Percent__c, 'Total above 1000 gives 10%');
    }

    @IsTest
    static void updatingQuantityRecalculatesTotal() {
        Order__c order = TestDataFactory.createOrders(1, true)[0];
        List<Order_Item__c> items = TestDataFactory.createItems(order.Id, 1, 1, 100, true);

        items[0].Quantity__c = 5;
        update items;

        Assert.areEqual(500, reloadOrder(order.Id).Total_Amount__c, 'Total should reflect the new quantity');
    }

    @IsTest
    static void deletingItemRecalculatesTotal() {
        Order__c order = TestDataFactory.createOrders(1, true)[0];
        List<Order_Item__c> items = TestDataFactory.createItems(order.Id, 2, 1, 100, true);

        delete items[0];

        Order__c result = reloadOrder(order.Id);
        Assert.areEqual(100, result.Total_Amount__c, 'One item of 100 should remain');
        Assert.areEqual(1, result.Item_Count__c, 'One item should remain');
    }

    @IsTest
    static void deletingOrderWithItemsDoesNotFail() {
        Order__c order = TestDataFactory.createOrders(1, true)[0];
        TestDataFactory.createItems(order.Id, 3, 1, 50, true);

        delete order;

        Assert.areEqual(0, [SELECT COUNT() FROM Order__c WHERE Id = :order.Id], 'Order should be deleted');
    }

    @IsTest
    static void bulkInsertOf200ItemsAcrossOrders() {
        List<Order__c> orders = TestDataFactory.createOrders(10, true);
        List<Order_Item__c> items = new List<Order_Item__c>();
        for (Order__c order : orders) {
            items.addAll(TestDataFactory.createItems(order.Id, 20, 1, 10, false));
        }

        Test.startTest();
        insert items;
        Test.stopTest();

        for (Order__c result : [SELECT Total_Amount__c, Item_Count__c FROM Order__c]) {
            Assert.areEqual(200, result.Total_Amount__c, 'Each order has 20 items of 10');
            Assert.areEqual(20, result.Item_Count__c, 'Each order has 20 items');
        }
    }
}
