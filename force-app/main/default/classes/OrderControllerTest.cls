@IsTest
private class OrderControllerTest {

    @IsTest
    static void getOrdersReturnsInsertedOrders() {
        TestDataFactory.createOrders(3, true);
        Test.startTest();
        List<Order__c> result = OrderController.getOrders();
        Test.stopTest();
        Assert.areEqual(3, result.size(), 'All three orders should be returned');
    }

    @IsTest
    static void previewDiscountReturnsExpectedTiers() {
        Assert.areEqual(0, OrderController.previewDiscount(100, 1));
        Assert.areEqual(5, OrderController.previewDiscount(600, 1));
        Assert.areEqual(10, OrderController.previewDiscount(1500, 1));
        Assert.areEqual(12, OrderController.previewDiscount(1500, 11));
    }
}
