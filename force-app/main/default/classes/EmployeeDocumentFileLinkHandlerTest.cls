@isTest
private class EmployeeDocumentFileLinkHandlerTest {

    private static Employee__c createEmployee() {

    Employee__c emp = new Employee__c(
        Employee_Full_Name__c = 'Test Employee',
        Employee_Email__c = 'testemployee@example.com',
        Department__c = 'IT',
        Designation__c = 'Developer',
        Joining_Date__c = Date.today(),
        Onboarding_Status__c = 'In Progress'
    );

    insert emp;

    return emp;
}

private static Employee_Document__c createDocument(Id employeeId) {

    Employee_Document__c doc = new Employee_Document__c(
        Employee__c = employeeId,
        Document_Type__c = 'PAN Card',
        Document_Status__c = 'Pending'
    );

    insert doc;

    return doc;
}

private static Id createFile(Id documentId) {

    ContentVersion file = new ContentVersion(
        Title = 'Test PAN Card',
        PathOnClient = 'TestPAN.pdf',
        VersionData = Blob.valueOf('Test file content'),
        FirstPublishLocationId = documentId
    );

    insert file;

    ContentVersion savedFile = [
        SELECT ContentDocumentId
        FROM ContentVersion
        WHERE Id = :file.Id
    ];

    return savedFile.ContentDocumentId;
}

@isTest
static void testDeleteLastFile() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Create Employee Document
    Employee_Document__c doc = createDocument(emp.Id);

    // Attach a file
    createFile(doc.Id);
    
    // Mark document as Verified
    doc.Document_Status__c = 'Verified';
    doc.Verification_Date__c = Date.today();
    update doc;

    // Find and delete the file link
    ContentDocumentLink fileLink = [
        SELECT Id
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :doc.Id
        LIMIT 1
    ];

    Test.startTest();

    delete fileLink;

    Test.stopTest();

    // Check updated document status
    Employee_Document__c updatedDoc = [
        SELECT Document_Status__c, Verification_Date__c
        FROM Employee_Document__c
        WHERE Id = :doc.Id
    ];

    System.assertEquals(
        'Pending',
        updatedDoc.Document_Status__c,
        'Document status should reset to Pending'
    );

    System.assertEquals(
        null,
        updatedDoc.Verification_Date__c,
        'Verification Date should be cleared'
    );
}

@isTest
static void testDeleteOneOfMultipleFiles() {

    Employee__c emp = createEmployee();

    Employee_Document__c doc = createDocument(emp.Id);

    // Attach two files
    Id firstFileId = createFile(doc.Id);
    createFile(doc.Id);

    // Verify the document
    doc.Document_Status__c = 'Verified';
    doc.Verification_Date__c = Date.today();
    update doc;

    // Find the first file link
    ContentDocumentLink fileLink = [
        SELECT Id
        FROM ContentDocumentLink
        WHERE LinkedEntityId = :doc.Id
        AND ContentDocumentId = :firstFileId
        LIMIT 1
    ];

    Test.startTest();

    delete fileLink;

    Test.stopTest();

    // Check document status
    Employee_Document__c updatedDoc = [
        SELECT Document_Status__c, Verification_Date__c
        FROM Employee_Document__c
        WHERE Id = :doc.Id
    ];

    System.assertEquals(
        'Verified',
        updatedDoc.Document_Status__c
    );

    System.assertEquals(
        Date.today(),
        updatedDoc.Verification_Date__c
    );
}
}