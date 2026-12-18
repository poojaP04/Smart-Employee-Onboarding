
public class EmployeeDocumentTriggerHandler {

    public static void validateDocuments(
        List<Employee_Document__c> newRecords,
        Map<Id, Employee_Document__c> oldMap
    ) {

        // Handle new Employee Document records
        if (oldMap == null) {

            for (Employee_Document__c doc : newRecords) {

                if (doc.Document_Status__c == 'Verified') {

                    doc.addError(
                        'New Employee Documents cannot be created as Verified. Please upload the document first.'
                    );
                }
            }

            return;
        }

        // Collect existing documents newly marked as Verified
        Set<Id> documentIds = new Set<Id>();

        for (Employee_Document__c doc : newRecords) {

            Employee_Document__c oldDoc = oldMap.get(doc.Id);

            if (
                doc.Document_Status__c == 'Verified' &&
                oldDoc.Document_Status__c != 'Verified'
            ) {
                documentIds.add(doc.Id);
            }
        }

        // Stop if no documents need verification
        if (documentIds.isEmpty()) {
            return;
        }

        // Find documents that have attached Salesforce Files
        Set<Id> documentsWithFiles = new Set<Id>();

        for (ContentDocumentLink cdl : [
            SELECT LinkedEntityId
            FROM ContentDocumentLink
            WHERE LinkedEntityId IN :documentIds
        ]) {
            documentsWithFiles.add(cdl.LinkedEntityId);
        }

        // Block verification when no file is attached
        for (Employee_Document__c doc : newRecords) {

            if (
                documentIds.contains(doc.Id) &&
                !documentsWithFiles.contains(doc.Id)
            ) {
                doc.addError(
                    'Please upload at least one document before marking this record as Verified.'
                );
            }
        }
    }
}
