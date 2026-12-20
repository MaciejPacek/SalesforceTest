public with sharing class ShipmentSelector {

    public static List<Shipment__c> selectByOrderId(Id orderId) {
        return [
            SELECT Id, Name, Order__c, Carrier__c, Tracking_Number__c, Status__c,
                   Shipped_Date__c, Delivered_Date__c
            FROM Shipment__c
            WHERE Order__c = :orderId
            ORDER BY CreatedDate DESC
        ];
    }
}
