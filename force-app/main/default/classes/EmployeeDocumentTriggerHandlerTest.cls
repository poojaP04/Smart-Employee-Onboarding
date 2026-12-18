
@isTest
private class EmployeeDocumentTriggerHandlerTest {

    // Creates sample Employee data for testing
    private static Employee__c createEmployee() {

        Employee__c emp = new Employee__c(
            Employee_Full_Name__c = 'Test Employee',
            Employee_Email__c = 'testemployee@example.com',
            Department__c = 'IT',
            Designation__c = 'Salesforce Developer',
            Joining_Date__c = Date.today()
        );

        insert emp;

        return emp;
    }

    // Creates sample Employee Document data for testing
private static Employee_Document__c createEmployeeDocument(Id employeeId) {

    Employee_Document__c doc = new Employee_Document__c(
        Document_Type__c = 'PAN Card',
        Document_Status__c = 'Pending',
        Employee__c = employeeId
    );

    insert doc;

    return doc;
}

@isTest
static void testVerificationWithoutFile() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Create Employee Document
    Employee_Document__c doc = createEmployeeDocument(emp.Id);

    // Start test execution
    Test.startTest();


    // Try to mark document as Verified
    doc.Document_Status__c = 'Verified';
    doc.Verification_Date__c = Date.today();

    Database.SaveResult result = Database.update(doc, false);

    // Stop test execution
    Test.stopTest();

    // Verify that Salesforce blocked the update
    System.assertEquals(
        false,
        result.isSuccess(),
        'Document verification should fail when no file is attached.'
    );

    // Verify the custom error message
    System.assert(
        result.getErrors()[0].getMessage().contains(
            'Please upload at least one document'
        ),
        'Expected file upload validation error.'
    );
}


@isTest
static void testVerificationWithFile() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Create Employee Document
    Employee_Document__c doc = createEmployeeDocument(emp.Id);

    // Create and attach a Salesforce File
    ContentVersion file = new ContentVersion(
        Title = 'PAN Card',
        PathOnClient = 'PANCard.pdf',
        VersionData = Blob.valueOf('Sample PAN Card content'),
        FirstPublishLocationId = doc.Id
    );

    insert file;

    // Start test execution
    Test.startTest();

    // Mark document as Verified
    doc.Document_Status__c = 'Verified';
    doc.Verification_Date__c = Date.today();

    Database.SaveResult result = Database.update(doc, false);

    // Stop test execution
    Test.stopTest();

    // Verify that the update succeeded
    System.assertEquals(
        true,
        result.isSuccess(),
        'Document verification should succeed when a file is attached.'
    );
}


@isTest
static void testUpdateAlreadyVerifiedDocument() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Create Employee Document
    Employee_Document__c doc = createEmployeeDocument(emp.Id);

    // Create and attach Salesforce File
    ContentVersion file = new ContentVersion(
        Title = 'PAN Card',
        PathOnClient = 'PANCard.pdf',
        VersionData = Blob.valueOf('Sample PAN Card content'),
        FirstPublishLocationId = doc.Id
    );

    insert file;

    // First update: Mark document as Verified
    doc.Document_Status__c = 'Verified';
    doc.Verification_Date__c = Date.today();

    update doc;

    // Second update: Change review comments only
    Test.startTest();

    doc.HR_Review_Comments__c = 'Document reviewed successfully.';

    Database.SaveResult result = Database.update(doc, false);

    Test.stopTest();

    // Verify that the update succeeded
    System.assertEquals(
        true,
        result.isSuccess(),
        'Updating an already Verified document should succeed.'
    );
}


@isTest
static void testBulkVerification() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Create three Employee Documents
    Employee_Document__c doc1 = createEmployeeDocument(emp.Id);
    Employee_Document__c doc2 = createEmployeeDocument(emp.Id);
    Employee_Document__c doc3 = createEmployeeDocument(emp.Id);

    // Attach files to Document 1 and Document 3
    List<ContentVersion> files = new List<ContentVersion>();

    files.add(new ContentVersion(
        Title = 'PAN Card 1',
        PathOnClient = 'PANCard1.pdf',
        VersionData = Blob.valueOf('Sample file 1'),
        FirstPublishLocationId = doc1.Id
    ));

    files.add(new ContentVersion(
        Title = 'PAN Card 3',
        PathOnClient = 'PANCard3.pdf',
        VersionData = Blob.valueOf('Sample file 3'),
        FirstPublishLocationId = doc3.Id
    ));

    insert files;

    // Prepare all three documents for verification
    List<Employee_Document__c> documents = new List<Employee_Document__c>();

    for (Employee_Document__c doc : new List<Employee_Document__c>{doc1, doc2, doc3}) {
        doc.Document_Status__c = 'Verified';
        doc.Verification_Date__c = Date.today();
        documents.add(doc);
    }

    // Update all records together
    Test.startTest();

    Database.SaveResult[] results = Database.update(documents, false);

    Test.stopTest();

    // Check each result
    System.assertEquals(true, results[0].isSuccess(),
        'Document 1 should be verified because it has a file.');

    System.assertEquals(false, results[1].isSuccess(),
        'Document 2 should be blocked because it has no file.');

    System.assertEquals(true, results[2].isSuccess(),
        'Document 3 should be verified because it has a file.');
}


@isTest
static void testCreateDocumentDirectlyAsVerified() {

    // Create Employee
    Employee__c emp = createEmployee();

    // Prepare a new Employee Document with Verified status
    Employee_Document__c doc = new Employee_Document__c(
        Document_Type__c = 'PAN Card',
        Document_Status__c = 'Verified',
        Verification_Date__c = Date.today(),
        Employee__c = emp.Id
    );

    // Attempt to insert the record
    Test.startTest();

    Database.SaveResult result = Database.insert(doc, false);

    Test.stopTest();

    // Verify that Salesforce blocked the insertion
    System.assertEquals(
        false,
        result.isSuccess(),
        'A new Employee Document should not be created directly as Verified.'
    );

    // Verify the custom error message
    System.assert(
        result.getErrors()[0].getMessage().contains(
            'New Employee Documents cannot be created as Verified'
        ),
        'Expected the direct creation validation error.'
    );
}

}
