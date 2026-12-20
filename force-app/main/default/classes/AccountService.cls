public with sharing class AccountService {

    /**
     * Returns the number of orders per account.
     */
    public static Map<Id, Integer> countOrdersByAccount(List<Account> accounts) {
        Map<Id, Integer> result = new Map<Id, Integer>();
        for (Account acc : accounts) {
            Integer orderCount = [SELECT COUNT() FROM Order__c WHERE Account__c = :acc.Id];
            result.put(acc.Id, orderCount);
        }
        return result;
    }
}
