@IsTest
private class ProductControllerTest {

    @IsTest
    static void returnsOnlyActiveProducts() {
        List<Product__c> products = TestDataFactory.createProducts(3, false);
        products[2].Active__c = false;
        insert products;

        List<Product__c> result = ProductController.getActiveProducts();

        Assert.areEqual(2, result.size(), 'Inactive product must not be returned');
    }
}
