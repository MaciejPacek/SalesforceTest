@IsTest
private class OpportunityFollowUpServiceTest {

    @IsTest
    static void createsTaskWhenOpportunityIsClosedWon() {
        Opportunity opp = TestDataFactory.createOpportunities(1, 'Closed Won', true)[0];

        List<Task> tasks = [SELECT Id, ActivityDate FROM Task WHERE WhatId = :opp.Id];

        Assert.areEqual(1, tasks.size(), 'One follow-up task expected');
        Assert.areEqual(opp.CloseDate.addDays(7), tasks[0].ActivityDate, 'Task due one week after close date');
    }

    @IsTest
    static void noTaskForOpenOpportunity() {
        Opportunity opp = TestDataFactory.createOpportunities(1, 'Prospecting', true)[0];
        Integer taskCount = [SELECT COUNT() FROM Task WHERE WhatId = :opp.Id];
        Assert.areEqual(0, taskCount, 'No task expected for an open opportunity');
    }
}
