public with sharing class EmployeeTriggerHandler {
    public static void checkEmplyessActive(List<Employee__c> empList){
        for(Employee__c iterEmp : empList){
            if(iterEmp.IsActive__c){
                iterEmp.addError('Active Employees cannot be deleted.');
            }
        }
    }

    public static void updateEmployeeCount(List<Employee__c> empList) {
        // Step 1: Collect all related Account IDs from the Employee records
        Set<Id> accountIds = new Set<Id>();
        for(Employee__c emp : empList){
            if(emp.Account__c != null){
                accountIds.add(emp.Account__c);
            }
        }

        if(accountIds.isEmpty()) return;

        // Step 2: Recalculate employee counts per Account using an aggregate query
        Map<Id, Integer> empCountMap = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Account__c, COUNT(Id) total
            FROM Employee__c
            WHERE Account__c IN :accountIds
            GROUP BY Account__c
        ]) {
            empCountMap.put((Id)ar.get('Account__c'), (Integer)ar.get('total'));
        }

        // Step 3: Build Account list to update
        List<Account> accountsToUpdate = new List<Account>();
        for (Id accId : accountIds) {
            Integer count = empCountMap.containsKey(accId) ? empCountMap.get(accId) : 0;
            accountsToUpdate.add(new Account(
                Id = accId,
                Employee_Count__c = count
            ));
        }

        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
        }
    }

    public static void updateEmployeeActive(List<Employee__c> newEmpList){
        List<Employee__c> empToUpdate = new List<Employee__c>();
        for(Employee__c iterEmp : newEmpList){
            Employee__c newEmp = new Employee__c();
            newEmp.Id = iterEmp.Id;
            newEmp.IsActive__c = true;
            empToUpdate.add(newEmp);
        }
        if(!empToUpdate.isEmpty()){
            update empToUpdate;
        }
    }
}