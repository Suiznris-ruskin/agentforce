public without sharing class CreateCaseFormController {
    
    @AuraEnabled
    public static String createCase(
        String subject, 
        String description
    ) {

        Case newCase = new Case();
        newCase.Subject = subject;
        newCase.Description = description;
        newCase.Status = 'New';
        insert newCase;
        return 'Case created successfully with ID: ' + newCase.Id;

    }
    
}