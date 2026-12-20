trigger OpportunityTrigger on Opportunity (after insert, after update) {
    OpportunityFollowUpService.createFollowUpTasks(Trigger.new);
}
