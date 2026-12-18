# Smart Employee Onboarding & HR Automation

A Salesforce-based HR automation application designed to streamline employee onboarding, manage onboarding tasks, and track employee document submissions and verification.

## Project Overview

The **Smart Employee Onboarding & HR Automation** project demonstrates how Salesforce can be used to automate employee onboarding activities, maintain employee records, and improve document management through Apex, Flows, custom objects, and Salesforce Files.

The application focuses on reducing manual HR activities, enforcing business rules, and maintaining consistency throughout the employee onboarding process.

## Business Problem

Traditional employee onboarding often involves manual coordination between HR teams, employees, and managers. This can lead to:

- Delays in completing onboarding activities.
- Difficulty tracking employee documents.
- Missing or incomplete documentation.
- Inconsistent verification processes.
- Limited visibility into onboarding progress.

## Solution

Developed a Salesforce application that provides a structured approach to employee onboarding through custom data models, automated date management, document verification controls, and Apex-based business validations.

## Key Features

### 1. Employee Management
- Created custom Employee records.
- Captured employee details, department, designation, joining date, and manager information.
- Configured related lists to display onboarding tasks and employee documents.

### 2. Onboarding Task Management
- Created a custom Onboarding Task object.
- Established a Master-Detail relationship with Employee.
- Captured task name, description, assignee, due date, priority, and status.

### 3. Employee Document Management
- Created a custom Employee Document object.
- Managed document types and verification statuses.
- Integrated Salesforce Files for document uploads.
- Added HR review comments and verification dates.

### 4. Automated Date Management
Implemented a Record-Triggered Flow to automatically populate:

- Submission Date when document status changes to Submitted.
- Verification Date when document status changes to Verified.

### 5. Apex-Based Document Validation
Implemented a Trigger Handler pattern to enforce document verification rules:

- Prevents documents from being created directly with Verified status.
- Prevents verification when no Salesforce File is attached.
- Supports bulk record processing.
- Allows updates to already verified documents without repeating the file check.

### 6. Validation Rules
Implemented validation rules to ensure:

- HR review comments are mandatory when a document is Rejected.
- Verification Date is mandatory when a document is Verified.

## Salesforce Data Model

| Object | Purpose |
|---|---|
| Employee__c | Stores employee information |
| Onboarding_Task__c | Stores employee onboarding tasks |
| Employee_Document__c | Stores employee document and verification details |

**Relationships:** Onboarding Task and Employee Document have Master-Detail relationships with Employee.

## Technical Implementation

| Area | Technologies |
|---|---|
| Backend Development | Apex, Apex Triggers, Trigger Handler |
| Automation | Record-Triggered Flows |
| Data Retrieval | SOQL |
| Business Validation | Validation Rules, addError() |
| Document Management | Salesforce Files, ContentDocumentLink |
| Testing | Apex Test Classes, Bulk Testing |
| Development Tools | VS Code, Salesforce CLI, Git, GitHub |

## Testing & Deployment

- Created an Apex test class with five test methods.
- Tested document verification with and without attached files.
- Tested bulk verification scenarios.
- Tested direct creation of documents with Verified status.
- Successfully validated and deployed the Apex components.
- All five Apex test methods passed during deployment validation.
- Performed manual testing of the document verification scenarios in Salesforce.

## Future Enhancements

- Automatic onboarding task creation.
- Department-based task assignment.
- Employee onboarding progress tracking.
- Overdue task notifications and escalations.
- Lightning Web Components for employee and HR dashboards.
- REST API integration for external HR systems.
- Enhanced reporting and dashboards.

## Project Status

**Current phase:** Core data model, document automation, Apex validations, and GitHub source control implemented.

Additional automation and Lightning Web Component development are planned.

---

**Developed as a Salesforce portfolio project to demonstrate practical Salesforce development, automation, data modeling, and Apex programming skills.**