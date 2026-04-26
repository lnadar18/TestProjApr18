public class AccountHandler {

    public static void updateOpportunities(List<Account> newList, Map<Id, Account> oldMap) {

        // Step 1: Identify Accounts where checkbox changed
        Set<Id> accountIds = new Set<Id>();

        for (Account acc : newList) {
            Account oldAcc = oldMap.get(acc.Id);

            if (acc.Closed_Oppty__c != oldAcc.Closed_Oppty__c) {
                accountIds.add(acc.Id);
            }
        }

        // Exit if no changes
        if (accountIds.isEmpty()) return;

        // Step 2: Get related Opportunities
        List<Opportunity> oppsToUpdate = [
            SELECT Id, StageName, AccountId
            FROM Opportunity
            WHERE AccountId IN :accountIds
        ];

        // Step 3: Map Accounts
        Map<Id, Account> accMap = new Map<Id, Account>(newList);

        // Step 4: Update stages
        for (Opportunity opp : oppsToUpdate) {
            Account acc = accMap.get(opp.AccountId);

            if (acc.Closed_Oppty__c == true) {
                opp.StageName = 'Closed Won';
            } else {
                opp.StageName = 'Prospecting';
            }
        }

        // Step 5: Bulk update
        if (!oppsToUpdate.isEmpty()) {
            update oppsToUpdate;
        }
    }
}