// =============================================================================
// SalesforceTest - seed data
// Creates 100 records for each object in the project and links them consistently:
//   Account, Opportunity, Product__c, Order__c, Order_Item__c,
//   Shipment__c, Return_Request__c, Integration_Log__c
// (plus follow-up Tasks created by OpportunityTrigger for Closed Won opportunities)
//
// Run:     sf apex run --file scripts/apex/seed-test-data.apex --target-org <alias>
// Remove:  sf apex run --file scripts/apex/cleanup-test-data.apex --target-org <alias>
//
// Requirements: the whole project (objects, classes, triggers) is deployed.
// Seeded Accounts have Site = 'SEED', Products have SKU__c starting with 'SEED-P-'.
// =============================================================================

// Optional: set to true to backdate some EMPTY Draft orders by 31-60 days (for the
// "close stale draft orders" batch). Needs the org setting "Set Audit Fields upon
// Record Creation" and the matching user permission, otherwise the insert fails.
Boolean BACKDATE_AUDIT_FIELDS = false;

if ([SELECT COUNT() FROM Product__c WHERE SKU__c LIKE 'SEED-P-%'] > 0) {
    throw new IllegalArgumentException('Seed data already exists. Run cleanup-test-data.apex first.');
}

// ---------------------------------------------------------------------------
// 1. Accounts (100): 10 name prefixes x 10 industries
// ---------------------------------------------------------------------------
String[] companyPrefixes = new String[]{'Acme', 'Globex', 'Initech', 'Umbrella', 'Hooli', 'Stark', 'Wayne', 'Wonka', 'Soylent', 'Vandelay'};
String[] companySuffixes = new String[]{'Logistics', 'Energy', 'Systems', 'Retail', 'Health', 'Bank', 'Manufacturing', 'Telecom', 'Consulting', 'Education'};
String[] industries = new String[]{'Transportation', 'Energy', 'Technology', 'Retail', 'Healthcare', 'Banking', 'Manufacturing', 'Telecommunications', 'Consulting', 'Education'};
String[] cities = new String[]{'Warsaw', 'Krakow', 'Gdansk', 'Wroclaw', 'Poznan', 'Lodz', 'Katowice', 'Lublin', 'Szczecin', 'Bialystok'};
String[] streets = new String[]{'Marszalkowska', 'Piotrkowska', 'Dluga', 'Swidnicka', 'Zlota', 'Mickiewicza', 'Kosciuszki', 'Sienkiewicza', 'Polna', 'Lipowa'};

List<Account> accounts = new List<Account>();
for (Integer p = 0; p < 10; p++) {
    for (Integer s = 0; s < 10; s++) {
        Integer n = accounts.size();
        accounts.add(new Account(
            Name = companyPrefixes[p] + ' ' + companySuffixes[s],
            Industry = industries[s],
            BillingCity = cities[Math.mod(n, 10)],
            BillingCountry = 'Poland',
            Phone = '+48 22 ' + String.valueOf(1000000 + n * 7919),
            Site = 'SEED'
        ));
    }
}
insert accounts;

// ---------------------------------------------------------------------------
// 2. Opportunities (100): 25 Closed Won (each gets a follow-up Task from the
//    trigger), 10 Closed Lost, the rest open
// ---------------------------------------------------------------------------
String[] stagePattern = new String[]{
    'Prospecting', 'Qualification', 'Needs Analysis', 'Proposal/Price Quote', 'Negotiation/Review',
    'Closed Won', 'Prospecting', 'Qualification', 'Needs Analysis', 'Closed Lost',
    'Proposal/Price Quote', 'Negotiation/Review', 'Closed Won', 'Prospecting', 'Qualification',
    'Closed Won', 'Needs Analysis', 'Closed Lost', 'Closed Won', 'Closed Won'
};
List<Opportunity> opportunities = new List<Opportunity>();
for (Integer i = 0; i < 100; i++) {
    String stage = stagePattern[Math.mod(i, 20)];
    Boolean isClosed = stage.startsWith('Closed');
    Integer dayOffset = 5 + Math.mod(i * 11, 85);
    Account acc = accounts[Math.mod(i * 7, 100)];
    opportunities.add(new Opportunity(
        Name = acc.Name + ' - Deal ' + String.valueOf(i + 1).leftPad(3, '0'),
        AccountId = acc.Id,
        StageName = stage,
        CloseDate = isClosed ? Date.today().addDays(-dayOffset) : Date.today().addDays(dayOffset),
        Amount = 5000 + Math.mod(i * 1373, 95000)
    ));
}
insert opportunities;

// ---------------------------------------------------------------------------
// 3. Products (100): 4 categories, every 10th has low stock (0-6),
//    every 10th (index 9) is inactive
// ---------------------------------------------------------------------------
String[] categories = new String[]{'Hardware', 'Software', 'Services', 'Accessories'};
Map<String, String[]> productBases = new Map<String, String[]>{
    'Hardware' => new String[]{'Laptop 14', 'Workstation', 'Server', 'Network Switch', 'Monitor 27'},
    'Software' => new String[]{'CRM License', 'Analytics Suite', 'Backup Software', 'Security Suite', 'Design Tool'},
    'Services' => new String[]{'Implementation Package', 'Support Plan', 'Training Day', 'Consulting Hour Pack', 'Audit'},
    'Accessories' => new String[]{'Keyboard', 'Mouse', 'Headset', 'USB-C Cable', 'Laptop Bag'}
};
List<Product__c> products = new List<Product__c>();
Integer baseIdx = 0;
for (Integer i = 0; i < 100; i++) {
    String category = categories[Math.mod(i, 4)];
    String[] bases = productBases.get(category);
    Integer stock = Math.mod(i, 10) == 0 ? Math.mod(i, 7) : 20 + Math.mod(i * 37, 480);
    products.add(new Product__c(
        Name = bases[Math.mod(baseIdx, bases.size())] + ' ' + String.valueOf(100 + i),
        SKU__c = 'SEED-P-' + String.valueOf(i + 1).leftPad(4, '0'),
        Unit_Price__c = 10 + Math.mod(i * 53, 90) * 10,
        Stock_Quantity__c = stock,
        Active__c = Math.mod(i, 10) != 9,
        Category__c = category
    ));
    if (Math.mod(i, 4) == 3) {
        baseIdx++;
    }
}
insert products;

List<Product__c> activeProducts = new List<Product__c>();
for (Product__c prod : products) {
    if (prod.Active__c) {
        activeProducts.add(prod);
    }
}

// ---------------------------------------------------------------------------
// 4. Orders (100): 35 Draft, 25 Submitted, 30 Shipped, 10 Cancelled
//    - first 20 orders belong to 4 "big" accounts (5 orders each)
//    - the remaining 80 are spread over accounts 4-69; accounts 70-99 have no orders
//    - 20 Draft orders stay empty (no items), all other orders get items
//    - Shipped orders: 60% Synced (with external id), 20% Failed, 20% Not Synced
// ---------------------------------------------------------------------------
List<Order__c> orders = new List<Order__c>();
List<Boolean> hasItems = new List<Boolean>();
Integer draftSeq = 0;
for (Integer i = 0; i < 100; i++) {
    Integer slot = Math.mod(i, 20);
    String status = slot < 7 ? 'Draft' : (slot < 12 ? 'Submitted' : (slot < 18 ? 'Shipped' : 'Cancelled'));
    Boolean withItems = true;
    if (status == 'Draft') {
        withItems = draftSeq < 15;
        draftSeq++;
    }
    hasItems.add(withItems);

    Integer accIdx = i < 20 ? Math.mod(i, 4) : 4 + Math.mod(i - 20, 66);
    Order__c ord = new Order__c(
        Status__c = status,
        Account__c = accounts[accIdx].Id,
        Shipping_Address__c = 'ul. ' + streets[Math.mod(i, 10)] + ' ' + String.valueOf(1 + Math.mod(i * 7, 120))
            + ', 00-' + String.valueOf(100 + Math.mod(i * 13, 900)) + ' ' + cities[Math.mod(i + 3, 10)] + ', Poland',
        Total_Amount__c = 0,
        Item_Count__c = 0
    );

    if (status == 'Shipped') {
        Integer syncSlot = Math.mod(i, 10);
        if (syncSlot < 6) {
            ord.Sync_Status__c = 'Synced';
            ord.External_Shipment_Id__c = 'EXT-' + String.valueOf(100000 + i * 37);
        } else if (syncSlot < 8) {
            ord.Sync_Status__c = 'Failed';
            ord.Error_Message__c = syncSlot == 6 ? 'HTTP 500: Internal Server Error' : 'Timeout after 10000 ms';
        } else {
            ord.Sync_Status__c = 'Not Synced';
        }
    }

    if (BACKDATE_AUDIT_FIELDS && status == 'Draft' && !withItems && Math.mod(draftSeq, 2) == 0) {
        Datetime oldDate = Datetime.now().addDays(-(31 + Math.mod(i, 30)));
        ord.put('CreatedDate', oldDate);
        ord.put('LastModifiedDate', oldDate);
    }
    orders.add(ord);
}
insert orders;

// ---------------------------------------------------------------------------
// 5. Order items (100): 22 items on two orders (11 each, to hit the "more than 10
//    items" discount), 1 item on 78 other orders. OrderItemTrigger recalculates
//    the order totals, and OrderTrigger then sets the discount.
// ---------------------------------------------------------------------------
List<Order_Item__c> items = new List<Order_Item__c>();
Integer prodCursor = 0;
for (Integer i = 0; i < 100; i++) {
    if (!hasItems[i]) {
        continue;
    }
    Integer itemsForOrder = (i == 7 || i == 12) ? 11 : 1;
    for (Integer k = 0; k < itemsForOrder; k++) {
        Product__c prod = activeProducts[Math.mod(prodCursor, activeProducts.size())];
        prodCursor++;
        Integer qty = itemsForOrder > 1 ? 1 + Math.mod(i + k, 3) : 1 + Math.mod(i * 7, 20);
        items.add(new Order_Item__c(
            Order__c = orders[i].Id,
            Product__c = prod.Id,
            SKU__c = prod.SKU__c,
            Quantity__c = qty,
            Unit_Price__c = prod.Unit_Price__c
        ));
    }
}
insert items;

// reload the orders (names and totals are calculated by the triggers)
Map<Id, Order__c> orderById = new Map<Id, Order__c>(orders);
orderById = new Map<Id, Order__c>([
    SELECT Id, Name, Status__c, Total_Amount__c, Item_Count__c, Discount_Percent__c
    FROM Order__c
    WHERE Id IN :orderById.keySet()
]);

List<Order__c> shippedOrders = new List<Order__c>();
for (Order__c ord : orders) {
    if (ord.Status__c == 'Shipped') {
        shippedOrders.add(ord);
    }
}

// ---------------------------------------------------------------------------
// 6. Shipments (100): 3-4 split shipments per Shipped order
//    45 Delivered, 30 In Transit (15 of them older than 14 days), 15 Pending, 10 Failed
// ---------------------------------------------------------------------------
String[] carriers = new String[]{'DHL', 'UPS', 'FedEx', 'InPost', 'Other'};
List<Shipment__c> shipments = new List<Shipment__c>();
for (Integer k = 0; k < 100; k++) {
    Order__c shippedOrder = shippedOrders[Math.mod(k, shippedOrders.size())];
    String carrier = carriers[Math.mod(k, 5)];
    Integer slot = Math.mod(k, 20);
    Shipment__c shp = new Shipment__c(
        Order__c = shippedOrder.Id,
        Carrier__c = carrier,
        Tracking_Number__c = carrier.toUpperCase() + String.valueOf(1000000000L + k * 7919L)
    );
    if (slot < 9) {
        Integer daysAgo = 10 + Math.mod(k * 5, 50);
        shp.Status__c = 'Delivered';
        shp.Shipped_Date__c = Date.today().addDays(-daysAgo);
        shp.Delivered_Date__c = Date.today().addDays(-daysAgo + 2 + Math.mod(k, 6));
    } else if (slot < 15) {
        Boolean stale = Math.mod(k, 2) == 0;
        Integer daysAgo = stale ? 15 + Math.mod(k * 3, 16) : 1 + Math.mod(k * 3, 10);
        shp.Status__c = 'In Transit';
        shp.Shipped_Date__c = Date.today().addDays(-daysAgo);
    } else if (slot < 18) {
        shp.Status__c = 'Pending';
    } else {
        shp.Status__c = 'Failed';
        shp.Shipped_Date__c = Date.today().addDays(-(5 + Math.mod(k * 7, 20)));
    }
    shipments.add(shp);
}
insert shipments;

// ---------------------------------------------------------------------------
// 7. Return requests (100): 3-4 per Shipped order; the refunds of one order add up
//    to 80% of its total, so every request stays below the order total
// ---------------------------------------------------------------------------
String[] reasons = new String[]{'Damaged', 'Wrong item', 'Not as described', 'Other'};
List<Return_Request__c> returnRequests = new List<Return_Request__c>();
for (Integer k = 0; k < 100; k++) {
    Integer orderPos = Math.mod(k, shippedOrders.size());
    Order__c reloaded = orderById.get(shippedOrders[orderPos].Id);
    Decimal orderTotal = reloaded.Total_Amount__c == null ? 0 : reloaded.Total_Amount__c;
    Integer requestsForOrder = orderPos < 10 ? 4 : 3;
    Integer slot = Math.mod(k, 10);
    returnRequests.add(new Return_Request__c(
        Order__c = reloaded.Id,
        Reason__c = reasons[Math.mod(k, 4)],
        Status__c = slot < 4 ? 'Requested' : (slot < 6 ? 'Approved' : (slot < 7 ? 'Rejected' : 'Refunded')),
        Refund_Amount__c = (orderTotal * 0.8 / requestsForOrder).setScale(2)
    ));
}
insert returnRequests;

// ---------------------------------------------------------------------------
// 8. Integration logs (100): ShippingAPI logs belong to Shipped orders, 30% errors
// ---------------------------------------------------------------------------
String[] logSources = new String[]{'ShippingAPI', 'ERP', 'PaymentGateway', 'Batch:StaleOrderCleanup'};
String[] errorMessages = new String[]{'HTTP 400: Invalid shipping address', 'HTTP 500: Internal Server Error', 'Timeout after 10000 ms', 'HTTP 401: Unauthorized'};
List<Integration_Log__c> logs = new List<Integration_Log__c>();
for (Integer k = 0; k < 100; k++) {
    String source = logSources[Math.mod(k, 4)];
    Boolean isError = Math.mod(k, 10) >= 7;
    Order__c linked = source == 'ShippingAPI' ? shippedOrders[Math.mod(k, shippedOrders.size())] : orders[Math.mod(k * 3, 100)];
    Order__c linkedReloaded = orderById.get(linked.Id);
    logs.add(new Integration_Log__c(
        Source__c = source,
        Status__c = isError ? 'Error' : 'Success',
        Message__c = isError ? errorMessages[Math.mod(k, 4)] : (source == 'ShippingAPI' ? 'HTTP 201: Shipment created' : 'Completed successfully'),
        Payload__c = JSON.serialize(new Map<String, Object>{
            'orderNumber' => linkedReloaded.Name,
            'status' => linkedReloaded.Status__c,
            'total' => linkedReloaded.Total_Amount__c
        }),
        Order__c = linked.Id
    ));
}
insert logs;

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------
System.debug('=== SEED DATA CREATED ===');
System.debug('Accounts:           ' + [SELECT COUNT() FROM Account WHERE Site = 'SEED']);
System.debug('Opportunities:      ' + [SELECT COUNT() FROM Opportunity WHERE Account.Site = 'SEED']);
System.debug('Follow-up Tasks:    ' + [SELECT COUNT() FROM Task WHERE WhatId IN (SELECT Id FROM Opportunity WHERE Account.Site = 'SEED')]);
System.debug('Products:           ' + [SELECT COUNT() FROM Product__c WHERE SKU__c LIKE 'SEED-P-%']);
System.debug('Orders:             ' + [SELECT COUNT() FROM Order__c WHERE Account__r.Site = 'SEED']);
System.debug('Order items:        ' + [SELECT COUNT() FROM Order_Item__c WHERE Order__r.Account__r.Site = 'SEED']);
System.debug('Shipments:          ' + [SELECT COUNT() FROM Shipment__c WHERE Order__r.Account__r.Site = 'SEED']);
System.debug('Return requests:    ' + [SELECT COUNT() FROM Return_Request__c WHERE Order__r.Account__r.Site = 'SEED']);
System.debug('Integration logs:   ' + [SELECT COUNT() FROM Integration_Log__c WHERE Order__r.Account__r.Site = 'SEED']);
for (AggregateResult ar : [
    SELECT Status__c st, COUNT(Id) cnt FROM Order__c WHERE Account__r.Site = 'SEED' GROUP BY Status__c
]) {
    System.debug('Orders ' + ar.get('st') + ': ' + ar.get('cnt'));
}
Map<Integer, Integer> discountCounts = new Map<Integer, Integer>();
for (Order__c summaryOrder : [SELECT Discount_Percent__c FROM Order__c WHERE Account__r.Site = 'SEED']) {
    Integer discountValue = summaryOrder.Discount_Percent__c == null ? 0 : summaryOrder.Discount_Percent__c.intValue();
    discountCounts.put(discountValue, discountCounts.containsKey(discountValue) ? discountCounts.get(discountValue) + 1 : 1);
}
List<Integer> discountKeys = new List<Integer>(discountCounts.keySet());
discountKeys.sort();
for (Integer discountKey : discountKeys) {
    System.debug('Orders with discount ' + discountKey + '%: ' + discountCounts.get(discountKey));
}
