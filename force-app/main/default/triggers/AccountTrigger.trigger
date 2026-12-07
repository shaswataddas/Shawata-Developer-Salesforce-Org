trigger AccountTrigger on Account (before insert , after insert, before update, after update) {

    if(Trigger.isBefore && Trigger.isInsert){
        AccountTriggerHandler.updateRating(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isInsert){
        AccountTriggerHandler.insertNewOpportunity(Trigger.new);
        AccountTriggerHandler.insertDefaultContactForBusinessAccount(Trigger.new);
    }
    if(Trigger.isUpdate){
        if(Trigger.isBefore){
            AccountTriggerHandler.updateDescriptionForPhone(Trigger.new,Trigger.oldMap);
        }
        if(Trigger.isAfter){
            if(PreventRecursion.isFirstCall){
                PreventRecursion.isFirstCall = false;
                // AccountTriggerHandler.updateRelatedOpportunities(Trigger.new,Trigger.oldMap);
                AccountTriggerHandler.updateAccountDescription(Trigger.new);
            }
        }
    }
}