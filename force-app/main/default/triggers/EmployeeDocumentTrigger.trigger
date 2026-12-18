trigger EmployeeDocumentTrigger on Employee_Document__c (before insert, before update) {

    EmployeeDocumentTriggerHandler.validateDocuments(
        Trigger.new,
        Trigger.oldMap
    );

}