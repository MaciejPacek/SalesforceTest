// =============================================================================
// SalesforceTest - removes ONLY the data created by seed-test-data.apex
// (Accounts with Site = 'SEED', everything linked to them, and Products with
// SKU__c starting with 'SEED-P-').
//
// Run: sf apex run --file scripts/apex/cleanup-test-data.apex --target-org <alias>
// =============================================================================

delete [SELECT Id FROM Return_Request__c WHERE Order__r.Account__r.Site = 'SEED'];
delete [SELECT Id FROM Shipment__c WHERE Order__r.Account__r.Site = 'SEED'];
delete [SELECT Id FROM Integration_Log__c WHERE Order__r.Account__r.Site = 'SEED'];

// order items are deleted together with their orders (master-detail)
delete [SELECT Id FROM Order__c WHERE Account__r.Site = 'SEED'];

// opportunities and their follow-up tasks are deleted together with the accounts
delete [SELECT Id FROM Account WHERE Site = 'SEED'];
delete [SELECT Id FROM Product__c WHERE SKU__c LIKE 'SEED-P-%'];

System.debug('=== SEED DATA REMOVED ===');
System.debug('Accounts left:     ' + [SELECT COUNT() FROM Account WHERE Site = 'SEED']);
System.debug('Products left:     ' + [SELECT COUNT() FROM Product__c WHERE SKU__c LIKE 'SEED-P-%']);
