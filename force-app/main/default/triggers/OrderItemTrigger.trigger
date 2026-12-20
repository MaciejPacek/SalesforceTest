trigger OrderItemTrigger on Order_Item__c (after insert, after update, after delete, after undelete) {
    if (Trigger.isInsert) {
        OrderItemTriggerHandler.afterInsert(Trigger.new);
    } else if (Trigger.isUpdate) {
        OrderItemTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
    } else if (Trigger.isDelete) {
        OrderItemTriggerHandler.afterDelete(Trigger.old);
    } else if (Trigger.isUndelete) {
        OrderItemTriggerHandler.afterUndelete(Trigger.new);
    }
}
