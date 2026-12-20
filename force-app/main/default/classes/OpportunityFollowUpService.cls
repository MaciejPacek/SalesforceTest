public with sharing class OpportunityFollowUpService {

    /**
     * Creates a follow-up task one week after the close date
     * for every opportunity that is Closed Won.
     */
    public static void createFollowUpTasks(List<Opportunity> opportunities) {
        for (Opportunity opp : opportunities) {
            if (opp.StageName == 'Closed Won') {
                Task followUp = new Task(
                    Subject = 'Follow up after won deal: ' + opp.Name,
                    WhatId = opp.Id,
                    OwnerId = opp.OwnerId,
                    ActivityDate = opp.CloseDate.addDays(7)
                );
                insert followUp;
            }
        }
    }
}
