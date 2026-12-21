trigger EmployeeDocumentFileLinkTrigger on ContentDocumentLink (after delete) {

    EmployeeDocumentFileLinkHandler.handleAfterDelete(
        Trigger.old
    );

}