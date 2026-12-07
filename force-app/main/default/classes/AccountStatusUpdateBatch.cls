public with sharing class AccountStatusUpdateBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Integer totalUpdatedAccount =0;
    public Database.QueryLocator start (Database.BatchableContext bc){
        return Database.getQueryLocator(
            'SELECT id,name,Account_Status_Custom__c from Account'
        );
    }

    public void execute(Database.BatchableContext bc, List<Account> scope){
        for(Account iterAcc : scope){
            iterAcc.Account_Status_Custom__c = 'New Entered';
        }
        Database.update(scope);
        totalUpdatedAccount = totalUpdatedAccount + scope.size();
    }

    public void finish(Database.BatchableContext bc){
        System.debug('Batch Job Finish');
        System.debug('Total Account updated - '+totalUpdatedAccount);
    }
}