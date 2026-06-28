public class ContactTriggerHandler {        
    public static void handleAfterInsert(List<Contact> newContacts) {        
        Set<Id> accountIds = new Set<Id>();
        for (Contact c : newContacts) {
            if (c.AccountId != null) {
                accountIds.add(c.AccountId);
            }
        }                
        
        if (accountIds.isEmpty()) {
            return;
           
        }                
                

        Map<Id, Integer> newContactCountByAccount = new Map<Id, Integer>();
        for (Contact c : newContacts) {
            if (c.AccountId != null) {
                Integer current = newContactCountByAccount.containsKey(c.AccountId) 
                    ? newContactCountByAccount.get(c.AccountId) 
                    : 0;
                newContactCountByAccount.put(c.AccountId, current + 1);
            }
        }                
                
        
        Map<Id, Account> accountsToUpdateMap = new Map<Id, Account>(
            [SELECT Id, Contact_Counter__c, Contacts_List__c              
             FROM Account              
             WHERE Id IN :accountIds]
        );                
        
        
        Map<Id, Account> finalAccountsToUpdate = new Map<Id, Account>();
        
        for (Id accId : accountsToUpdateMap.keySet()) {
            Account acc = accountsToUpdateMap.get(accId);
            
            
            Integer existingCount = acc.Contact_Counter__c != null 
                ? Integer.valueOf(acc.Contact_Counter__c) 
                : 0;
                
            Integer newCount = newContactCountByAccount.get(accId);
            Integer finalCount = existingCount + newCount;                        
            
            // Values update karo
            acc.Contact_Counter__c = finalCount;
            acc.Contacts_List__c = buildContactListString(finalCount);
            
            finalAccountsToUpdate.put(acc.Id, acc);
        }                
                
        
        if (!finalAccountsToUpdate.isEmpty()) {
            update finalAccountsToUpdate.values();
        }    
    }        
        
   
    private static String buildContactListString(Integer count) {        
        List<String> parts = new List<String>();        
        for (Integer i = 1; i <= count; i++) {            
            parts.add('c' + i);        
        }        
        return String.join(parts, ',');    
    }
}