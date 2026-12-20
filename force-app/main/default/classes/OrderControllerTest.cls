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
    static void getShipmentsReturnsShipmentsOfTheOrder() {
        List<Order__c> orders = TestDataFactory.createOrders(2, true);
        insert new List<Shipment__c>{
            new Shipment__c(Order__c = orders[0].Id, Carrier__c = 'DHL', Tracking_Number__c = 'TRK-1'),
            new Shipment__c(Order__c = orders[1].Id, Carrier__c = 'UPS', Tracking_Number__c = 'TRK-2')
        };

        List<Shipment__c> result = OrderController.getShipments(orders[0].Id);

        Assert.areEqual(1, result.size(), 'Only shipments of the requested order');
        Assert.areEqual('TRK-1', result[0].Tracking_Number__c);
    }

    @IsTest
    static void previewDiscountReturnsExpectedTiers() {
        Assert.areEqual(0, OrderController.previewDiscount(100, 1));
        Assert.areEqual(5, OrderController.previewDiscount(600, 1));
        Assert.areEqual(10, OrderController.previewDiscount(1500, 1));
        Assert.areEqual(12, OrderController.previewDiscount(1500, 11));
    }
}
