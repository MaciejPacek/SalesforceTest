trigger OrderTrigger on Order__c (before insert, before update) {
    if (Trigger.isInsert) {
        OrderTriggerHandler.beforeInsert(Trigger.new);
    } else if (Trigger.isUpdate) {
        OrderTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
    }
}
