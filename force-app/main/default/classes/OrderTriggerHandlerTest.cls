@IsTest
private class OrderTriggerHandlerTest {

    private static Order__c insertOrderWith(Decimal total, Integer itemCount) {
        Order__c order = TestDataFactory.createOrders(1, false)[0];
        order.Total_Amount__c = total;
        order.Item_Count__c = itemCount;
        insert order;
        return [SELECT Id, Discount_Percent__c FROM Order__c WHERE Id = :order.Id];
    }

    @IsTest
    static void noDiscountForSmallOrder() {
        Order__c result = insertOrderWith(400, 3);
        Assert.areEqual(0, result.Discount_Percent__c, 'No discount expected below 500');
    }

    @IsTest
    static void fivePercentAbove500() {
        Order__c result = insertOrderWith(600, 3);
        Assert.areEqual(5, result.Discount_Percent__c, '5% expected above 500');
    }

    @IsTest
    static void tenPercentAbove1000() {
        Order__c result = insertOrderWith(1500, 3);
        Assert.areEqual(10, result.Discount_Percent__c, '10% expected above 1000');
    }

    @IsTest
    static void extraTwoPercentForManyItems() {
        Order__c result = insertOrderWith(1500, 11);
        Assert.areEqual(12, result.Discount_Percent__c, '10% + 2% expected');
    }

    @IsTest
    static void discountRecalculatedOnUpdate() {
        Order__c order = insertOrderWith(400, 3);
        order.Total_Amount__c = 700;
        update order;
        Order__c result = [SELECT Discount_Percent__c FROM Order__c WHERE Id = :order.Id];
        Assert.areEqual(5, result.Discount_Percent__c, 'Discount should be recalculated on update');
    }

    @IsTest
    static void bulkInsertOf200Orders() {
        List<Order__c> orders = TestDataFactory.createOrders(200, false);
        for (Order__c order : orders) {
            order.Total_Amount__c = 1200;
            order.Item_Count__c = 2;
        }
        Test.startTest();
        insert orders;
        Test.stopTest();
        for (Order__c result : [SELECT Discount_Percent__c FROM Order__c]) {
            Assert.areEqual(10, result.Discount_Percent__c, 'Every order should get 10%');
        }
    }
}
