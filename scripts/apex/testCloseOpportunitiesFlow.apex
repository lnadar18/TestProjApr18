// ─────────────────────────────────────────────────────────────
// Test: Close Opportunities On Account Flow
// Uses a Savepoint so ALL changes are rolled back at the end
// No real data will be permanently affected
// ─────────────────────────────────────────────────────────────

Savepoint sp = Database.setSavepoint();

try {
    // STEP 1 — Find Dickenson plc
    Account acc = [
        SELECT Id, Name, ClosedOpportunity__c
        FROM Account
        WHERE Name = 'Dickenson plc'
        LIMIT 1
    ];
    System.debug('✅ Account found: ' + acc.Name + ' | Id: ' + acc.Id);
    System.debug('   ClosedOpportunity__c BEFORE: ' + acc.ClosedOpportunity__c);

    // STEP 2 — Show Opportunities BEFORE
    List<Opportunity> oppsBefore = [
        SELECT Id, Name, StageName, Previous_Stage__c, IsClosed
        FROM Opportunity
        WHERE AccountId = :acc.Id
        ORDER BY Name
    ];
    System.debug('─────────────────────────────────────');
    System.debug('📋 Opportunities BEFORE (' + oppsBefore.size() + ' found):');
    for (Opportunity opp : oppsBefore) {
        System.debug('   Opp: ' + opp.Name
            + ' | Stage: ' + opp.StageName
            + ' | Previous_Stage__c: ' + opp.Previous_Stage__c
            + ' | IsClosed: ' + opp.IsClosed);
    }

    // STEP 3 — Trigger flow: set ClosedOpportunity__c = true
    System.debug('─────────────────────────────────────');
    System.debug('🚀 Triggering flow — setting ClosedOpportunity__c = true...');
    acc.ClosedOpportunity__c = true;
    update acc;
    System.debug('✅ Account updated — flow triggered');

    // STEP 4 — Show Opportunities AFTER
    List<Opportunity> oppsAfter = [
        SELECT Id, Name, StageName, Previous_Stage__c, IsClosed
        FROM Opportunity
        WHERE AccountId = :acc.Id
        ORDER BY Name
    ];
    System.debug('─────────────────────────────────────');
    System.debug('📋 Opportunities AFTER:');
    for (Opportunity opp : oppsAfter) {
        System.debug('   Opp: ' + opp.Name
            + ' | Stage: ' + opp.StageName
            + ' | Previous_Stage__c: ' + opp.Previous_Stage__c
            + ' | IsClosed: ' + opp.IsClosed);
    }

    // STEP 5 — Summary
    System.debug('─────────────────────────────────────');
    Integer closedWonCount = 0;
    Integer skippedCount   = 0;
    for (Opportunity opp : oppsAfter) {
        if (opp.StageName == 'Closed Won') closedWonCount++;
        else skippedCount++;
    }
    System.debug('📊 RESULT SUMMARY:');
    System.debug('   Moved to Closed Won : ' + closedWonCount);
    System.debug('   Skipped (already closed or no change): ' + skippedCount);
    System.debug('   Total Opportunities : ' + oppsAfter.size());

} catch (Exception e) {
    System.debug('❌ ERROR: ' + e.getMessage());
    System.debug('   Stack: ' + e.getStackTraceString());
} finally {
    // ROLLBACK — no permanent changes
    Database.rollback(sp);
    System.debug('─────────────────────────────────────');
    System.debug('🔄 ROLLBACK COMPLETE — no real data was changed');
}
