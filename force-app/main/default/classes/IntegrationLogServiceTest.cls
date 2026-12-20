@IsTest
private class IntegrationLogServiceTest {

    @IsTest
    static void logsSuccessEntryLinkedToOrder() {
        Order__c order = TestDataFactory.createOrders(1, true)[0];

        IntegrationLogService.log('ShippingAPI', IntegrationLogService.STATUS_SUCCESS, 'Created', order.Id);

        Integration_Log__c result = [SELECT Source__c, Status__c, Message__c, Order__c FROM Integration_Log__c];
        Assert.areEqual('ShippingAPI', result.Source__c);
        Assert.areEqual('Success', result.Status__c);
        Assert.areEqual('Created', result.Message__c);
        Assert.areEqual(order.Id, result.Order__c);
    }

    @IsTest
    static void acceptsNullMessage() {
        IntegrationLogService.log('ShippingAPI', IntegrationLogService.STATUS_ERROR, null, null);
        Assert.areEqual(1, [SELECT COUNT() FROM Integration_Log__c WHERE Status__c = 'Error']);
    }

    @IsTest
    static void truncatesVeryLongMessages() {
        String longMessage = 'x'.repeat(40000);
        IntegrationLogService.log('ShippingAPI', IntegrationLogService.STATUS_ERROR, longMessage, null);
        Integration_Log__c result = [SELECT Message__c FROM Integration_Log__c];
        Assert.areEqual(32768, result.Message__c.length(), 'Message should be cut to the field length');
    }

    @IsTest
    static void logsInBulk() {
        List<Integration_Log__c> logs = new List<Integration_Log__c>();
        for (Integer i = 0; i < 200; i++) {
            logs.add(IntegrationLogService.build('Batch', IntegrationLogService.STATUS_SUCCESS, 'Row ' + i, null, null));
        }
        IntegrationLogService.logAll(logs);
        Assert.areEqual(200, [SELECT COUNT() FROM Integration_Log__c]);
    }
}
