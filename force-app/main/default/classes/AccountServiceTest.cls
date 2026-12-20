@IsTest
private class AccountServiceTest {

    @IsTest
    static void countsOrdersPerAccount() {
        List<Account> accounts = TestDataFactory.createAccounts(2, true);
        List<Order__c> orders = TestDataFactory.createOrders(3, false);
        orders[0].Account__c = accounts[0].Id;
        orders[1].Account__c = accounts[0].Id;
        orders[2].Account__c = accounts[1].Id;
        insert orders;

        Map<Id, Integer> result = AccountService.countOrdersByAccount(accounts);

        Assert.areEqual(2, result.get(accounts[0].Id), 'First account has two orders');
        Assert.areEqual(1, result.get(accounts[1].Id), 'Second account has one order');
    }

    @IsTest
    static void returnsZeroForAccountWithoutOrders() {
        List<Account> accounts = TestDataFactory.createAccounts(1, true);
        Map<Id, Integer> result = AccountService.countOrdersByAccount(accounts);
        Assert.areEqual(0, result.get(accounts[0].Id), 'No orders expected');
    }
}
