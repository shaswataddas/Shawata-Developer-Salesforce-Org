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
}