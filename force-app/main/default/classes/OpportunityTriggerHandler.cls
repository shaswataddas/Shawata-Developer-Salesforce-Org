public with sharing class OpportunityTriggerHandler {
    public static void updateRelatedAccountAmount(List<Opportunity> opportunityList){
        Set<Id> accountIds = new Set<Id>();
        Map<Id,Decimal> accountAmountMap = new Map<Id,Decimal>();
        for(Opportunity opp : opportunityList){
            if(opp.AccountId != null){
                accountIds.add(opp.AccountId);
            }
        }
        List<AggregateResult> relatedOpportunities = [SELECT SUM(Amount) total, AccountId FROM Opportunity WHERE AccountId IN :accountIds GROUP BY AccountId];
        for(AggregateResult ar : relatedOpportunities){
            accountAmountMap.put((Id)ar.get('AccountId'), (Decimal)ar.get('total'));
        }
        List<Account> accountsToUpdate = new List<Account>();
        for(Id accId : accountIds){
            Decimal totalAmount = accountAmountMap.containsKey(accId) ? accountAmountMap.get(accId) : 0;
            accountsToUpdate.add(new Account(
                Id = accId,
                AnnualRevenue = totalAmount
            ));
        }
        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
    }
    public static void setPriority(List<Opportunity> newOpportunityList){
        for(Opportunity iterOpportunity : newOpportunityList){
            if(iterOpportunity.Amount != null && iterOpportunity.amount > 1000000){
                iterOpportunity.Priority__c = 'High';
            }else{
                iterOpportunity.Priority__c = 'Normal';
            }
        }
    }
    public static void createTasksForHighValueOpportunities(List<Opportunity> opportunityList){
        List<Task> newFollowupTask = new List<Task>();
        for(Opportunity iterOpportunity : opportunityList){
            if(iterOpportunity.Priority__c != null && iterOpportunity.Priority__c == 'High'){
                newFollowupTask.add(
                    new Task(
                        Subject = 'Follow up Task for High valued Opportunity',
                        Status = 'Not Started',
                        Priority = 'High',
                        ActivityDate = Date.today().addDays(7),
                        OwnerId = UserInfo.getUserId(),
                        WhatId = iterOpportunity.Id
                    )
                );
            }
        }
        if(!newFollowupTask.isEmpty()){
            insert newFollowupTask;
        }
    }
}