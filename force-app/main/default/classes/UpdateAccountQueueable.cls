public with sharing class UpdateAccountQueueable implements Queueable {
    
    private List<Account> accountList;
    private Id parentAccId;

    public UpdateAccountQueueable(List<Account> accountList, Id parentAccId) {
        this.accountList = accountList;
        this.parentAccId = parentAccId;
    }

    public void execute(QueueableContext context){
        for(Account acc : accountList){
            acc.ParentId = parentAccId;
        }
        Database.update(accountList);
    }
}