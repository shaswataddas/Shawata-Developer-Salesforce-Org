public with sharing class AccountTriggerHandler {
    public static void updateRating(List<Account> accountList){
        for(Account iterAccount : accountList){
            if(iterAccount.Industry != null && iterAccount.Industry == 'Media'){
                iterAccount.Rating = 'Hot';
            }
        }
    }

    public static void insertNewOpportunity(List<Account> accountList){
        List<Opportunity> opportunityList = new List<Opportunity>();
        for(Account iterAccount : accountList){
            Opportunity newOpportunity = new Opportunity();
            if(iterAccount.IsPersonAccount == true){
                newOpportunity.Name = iterAccount.LastName + ' Opportunity';
            }else{
                newOpportunity.Name = iterAccount.Name;
            }
            
            newOpportunity.StageName = 'Prospecting';
            newOpportunity.CloseDate = Date.today().addDays(10);
            newOpportunity.AccountId = iterAccount.Id;
            opportunityList.add(newOpportunity);
        }
        if(!opportunityList.isEmpty()){
            insert opportunityList;
        }
    }

    public static void updateDescriptionForPhone(List<Account> newAccountList, Map<Id, Account> oldAccountMap){
        for(Account iterAccount : newAccountList){
            Account oldAccount = oldAccountMap.get(iterAccount.Id);
            if(oldAccount != null && iterAccount.Phone != oldAccount.Phone){
                iterAccount.Description = 'Phone Number has been updated';
            }
        }
    }

    public static void updateRelatedOpportunities(List<Account> newAccountList, Map<Id, Account> oldAccountMap){
        List<Opportunity> opportunityToUpdate = new List<Opportunity>();
        Map<Id, Account> changedAccounts = new Map<Id, Account>();
        for(Account iterAccount : newAccountList){
            if(oldAccountMap != null && iterAccount.Phone != oldAccountMap.get(iterAccount.Id).Phone){
                changedAccounts.put(iterAccount.Id, iterAccount);
            }
        }
        if(!changedAccounts.isEmpty()){
            List<Opportunity> relatedOpportunities = [SELECT Id, AccountId, Description FROM Opportunity WHERE AccountId IN :changedAccounts.keySet()];
            for(Opportunity iterOpp : relatedOpportunities){
                Account relatedAccount = changedAccounts.get(iterOpp.AccountId);
                iterOpp.Description = 'Related Account Phone Number has been updated to: ' + relatedAccount.Phone;
                opportunityToUpdate.add(iterOpp);
            }
            if(!opportunityToUpdate.isEmpty()){
                update opportunityToUpdate;
            }
        }
    }

    public static void updateAccountDescription(List<Account> newAccountList){
        List<Account> accountsToUpdate = new List<Account>();
        for(Account iterAccount : newAccountList){
            Account accToUpdate = new Account();
            accToUpdate.Id = iterAccount.Id;
            accToUpdate.Description = 'Account has been updated on ' + String.valueOf(DateTime.now());
            accountsToUpdate.add(accToUpdate);
        }
        if(!accountsToUpdate.isEmpty()){
            update accountsToUpdate;
        }
    }

    public static void insertDefaultContactForBusinessAccount(List<Account> newAccountList){
        List<Contact> contactsToInsert = new List<Contact>();
        for(Account iterAccount : newAccountList){
            if(iterAccount.IsPersonAccount == false){
                Contact defaultContact = new Contact(
                    FirstName = 'Default',
                    LastName = iterAccount.Name,
                    AccountId = iterAccount.Id,
                    Email = iterAccount.PersonEmail
                );
                contactsToInsert.add(defaultContact);
            }
        }
        if(!contactsToInsert.isEmpty()){
            insert contactsToInsert;
        }
    }
}