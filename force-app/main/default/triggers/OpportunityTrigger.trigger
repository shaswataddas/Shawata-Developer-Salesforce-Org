trigger OpportunityTrigger on Opportunity (after insert, after update, after delete) {
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            OpportunityTriggerHandler.updateRelatedAccountAmount(Trigger.new);
        }
        if(Trigger.isUpdate){
            OpportunityTriggerHandler.updateRelatedAccountAmount(Trigger.new);
        }
        if(Trigger.isDelete){
            OpportunityTriggerHandler.updateRelatedAccountAmount(Trigger.old);
        }
    }
}