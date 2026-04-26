// ─────────────────────────────────────────────────────────────
// Test: Close Opportunities On Account Flow — REVERT PATH
// Step 1: Set ClosedOpportunity__c = true  (saves Previous_Stage__c)
// Step 2: Set ClosedOpportunity__c = false (reverts stages back)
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

    // STEP 2 — Show Opportunities BEFORE anything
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

    // STEP 3 — First trigger Close Won path
    System.debug('─────────────────────────────────────');
    System.debug('🚀 PHASE 1 — Setting ClosedOpportunity__c = true...');
    acc.ClosedOpportunity__c = true;
    update acc;
    System.debug('✅ Close Won flow triggered');

    // STEP 4 — Show Opportunities after Close Won
    List<Opportunity> oppsAfterClose = [
        SELECT Id, Name, StageName, Previous_Stage__c, IsClosed
        FROM Opportunity
        WHERE AccountId = :acc.Id
        ORDER BY Name
    ];
    System.debug('─────────────────────────────────────');
    System.debug('📋 Opportunities AFTER Close Won:');
    for (Opportunity opp : oppsAfterClose) {
        System.debug('   Opp: ' + opp.Name
            + ' | Stage: ' + opp.StageName
            + ' | Previous_Stage__c: ' + opp.Previous_Stage__c
            + ' | IsClosed: ' + opp.IsClosed);
    }

    // STEP 5 — Now trigger Revert path
    System.debug('─────────────────────────────────────');
    System.debug('🔁 PHASE 2 — Setting ClosedOpportunity__c = false (Revert)...');
    acc.ClosedOpportunity__c = false;
    update acc;
    System.debug('✅ Revert flow triggered');

    // STEP 6 — Show Opportunities after Revert
    List<Opportunity> oppsAfterRevert = [
        SELECT Id, Name, StageName, Previous_Stage__c, IsClosed
        FROM Opportunity
        WHERE AccountId = :acc.Id
        ORDER BY Name
    ];
    System.debug('─────────────────────────────────────');
    System.debug('📋 Opportunities AFTER Revert:');
    for (Opportunity opp : oppsAfterRevert) {
        System.debug('   Opp: ' + opp.Name
            + ' | Stage: ' + opp.StageName
            + ' | Previous_Stage__c: ' + opp.Previous_Stage__c
            + ' | IsClosed: ' + opp.IsClosed);
    }

    // STEP 7 — Summary
    System.debug('─────────────────────────────────────');
    System.debug('📊 REVERT RESULT SUMMARY:');
    Integer revertedCount  = 0;
    Integer notReverted    = 0;
    for (Integer i = 0; i < oppsBefore.size(); i++) {
        String originalStage = oppsBefore[i].StageName;
        String revertedStage = oppsAfterRevert[i].StageName;
        String prevStage     = oppsAfterRevert[i].Previous_Stage__c;
        Boolean success      = (originalStage == revertedStage) && (prevStage == null);
        if (success) revertedCount++;
        else notReverted++;
        System.debug('   ' + oppsBefore[i].Name
            + ' | Original: ' + originalStage
            + ' → Reverted to: ' + revertedStage
            + ' | Previous_Stage__c cleared: ' + (prevStage == null)
            + ' | ' + (success ? '✅ PASS' : '❌ FAIL'));
    }
    System.debug('   Total Reverted Successfully : ' + revertedCount);
    System.debug('   Failed to Revert            : ' + notReverted);

} catch (Exception e) {
    System.debug('❌ ERROR: ' + e.getMessage());
    System.debug('   Stack: ' + e.getStackTraceString());
} finally {
    Database.rollback(sp);
    System.debug('─────────────────────────────────────');
    System.debug('🔄 ROLLBACK COMPLETE — no real data was changed');
}
