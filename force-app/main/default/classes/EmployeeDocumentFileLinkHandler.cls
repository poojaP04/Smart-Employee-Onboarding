
public class EmployeeDocumentFileLinkHandler {

    public static void handleAfterDelete(
        List<ContentDocumentLink> deletedLinks
    ) {

        // Get Employee Document IDs
        Set<Id> documentIds = new Set<Id>();

        for (ContentDocumentLink link : deletedLinks) {

        if (link.LinkedEntityId.getSObjectType() ==
            Employee_Document__c.SObjectType) {

            documentIds.add(link.LinkedEntityId);
        }
     }

        if (documentIds.isEmpty()) {
            return;
        }

        // Find Verified documents
        List<Employee_Document__c> docsToUpdate = [
            SELECT Id, Document_Status__c, Verification_Date__c
            FROM Employee_Document__c
            WHERE Id IN :documentIds
            AND Document_Status__c = 'Verified'
        ];

        // Check remaining files
        Set<Id> documentsWithFiles = new Set<Id>();

        for (ContentDocumentLink link : [
            SELECT LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :documentIds
        ]) {
            documentsWithFiles.add(link.LinkedEntityId);
        }

        // Reset status if no file remains
        for (Employee_Document__c doc : docsToUpdate) {

            if (!documentsWithFiles.contains(doc.Id)) {
                doc.Document_Status__c = 'Pending';
                doc.Verification_Date__c = null;
            }
        }

        if (!docsToUpdate.isEmpty()) {
            update docsToUpdate;
        }
    }
}
