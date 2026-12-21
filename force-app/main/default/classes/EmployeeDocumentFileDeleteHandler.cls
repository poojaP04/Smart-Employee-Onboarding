public class EmployeeDocumentFileDeleteHandler {

    public static void handleBeforeDelete(
        List<ContentDocument> deletedFiles
    ) {

        // Store the IDs of deleted files
        Set<Id> fileIds = new Set<Id>();

        for (ContentDocument file : deletedFiles) {
            fileIds.add(file.Id);
        }

        // Find Employee Documents linked to deleted files
        Set<Id> documentIds = new Set<Id>();

        for (ContentDocumentLink link : [
            SELECT LinkedEntityId
            FROM ContentDocumentLink
            WHERE ContentDocumentId IN :fileIds
        ]) {

            if (link.LinkedEntityId.getSObjectType() ==
                Employee_Document__c.SObjectType) {

                documentIds.add(link.LinkedEntityId);
            }
        }

        // Stop if no Employee Documents are involved
        if (documentIds.isEmpty()) {
            return;
        }

        // Find remaining files
        Set<Id> documentsWithFiles = new Set<Id>();

        for (ContentDocumentLink link : [
            SELECT LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :documentIds
            AND ContentDocumentId NOT IN :fileIds
        ]) {
            documentsWithFiles.add(link.LinkedEntityId);
        }

        // Find Verified documents
        List<Employee_Document__c> docsToUpdate = [
        SELECT Id, Document_Status__c, Submission_Date__c, Verification_Date__c            FROM Employee_Document__c
            WHERE Id IN :documentIds
            AND Document_Status__c = 'Verified'
        ];

        // Reset documents with no remaining files
        List<Employee_Document__c> documentsToReset =
            new List<Employee_Document__c>();

        for (Employee_Document__c doc : docsToUpdate) {

            if (!documentsWithFiles.contains(doc.Id)) {

                doc.Document_Status__c = 'Pending';
                doc.Verification_Date__c = null;
                doc.Submission_Date__c = null;

                documentsToReset.add(doc);
            }
        }

        // Save only changed records
        if (!documentsToReset.isEmpty()) {
            update documentsToReset;
        }
    }

}