@IsTest
public class TestDataFactory {

    public static List<Order__c> createOrders(Integer count, Boolean doInsert) {
        List<Order__c> orders = new List<Order__c>();
        for (Integer i = 0; i < count; i++) {
            orders.add(new Order__c(
                Status__c = 'Draft',
                Shipping_Address__c = (i + 1) + ' Test Street, Warsaw',
                Total_Amount__c = 0,
                Item_Count__c = 0
            ));
        }
        if (doInsert) {
            insert orders;
        }
        return orders;
    }

    public static List<Order_Item__c> createItems(
        Id orderId, Integer count, Decimal quantity, Decimal unitPrice, Boolean doInsert
    ) {
        List<Order_Item__c> items = new List<Order_Item__c>();
        for (Integer i = 0; i < count; i++) {
            items.add(new Order_Item__c(
                Order__c = orderId,
                SKU__c = 'SKU-' + (i + 1),
                Quantity__c = quantity,
                Unit_Price__c = unitPrice
            ));
        }
        if (doInsert) {
            insert items;
        }
        return items;
    }

    public static List<Account> createAccounts(Integer count, Boolean doInsert) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < count; i++) {
            accounts.add(new Account(Name = 'Test Account ' + (i + 1)));
        }
        if (doInsert) {
            insert accounts;
        }
        return accounts;
    }

    public static List<Opportunity> createOpportunities(Integer count, String stageName, Boolean doInsert) {
        List<Opportunity> opportunities = new List<Opportunity>();
        for (Integer i = 0; i < count; i++) {
            opportunities.add(new Opportunity(
                Name = 'Test Opportunity ' + (i + 1),
                StageName = stageName,
                CloseDate = Date.today().addDays(30)
            ));
        }
        if (doInsert) {
            insert opportunities;
        }
        return opportunities;
    }

    public static List<Product__c> createProducts(Integer count, Boolean doInsert) {
        List<Product__c> products = new List<Product__c>();
        for (Integer i = 0; i < count; i++) {
            products.add(new Product__c(
                Name = 'Test Product ' + (i + 1),
                SKU__c = 'PRD-' + (i + 1),
                Unit_Price__c = 100 + i,
                Stock_Quantity__c = 50,
                Active__c = true,
                Category__c = 'Hardware'
            ));
        }
        if (doInsert) {
            insert products;
        }
        return products;
    }
}
