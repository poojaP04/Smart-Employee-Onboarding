trigger EmployeeDocumentFileDeleteTrigger on ContentDocument (before delete) {

    EmployeeDocumentFileDeleteHandler.handleBeforeDelete(
        Trigger.old
    );

}