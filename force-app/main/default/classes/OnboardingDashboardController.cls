public with sharing class OnboardingDashboardController {
    @AuraEnabled(cacheable=true)
    public static List<Employee__c> getEmployeesWithTasks() {
        return [
            SELECT Id, Name, Joining_Date__c, Background_Check_Status__c,
                   (SELECT Name, Status__c FROM Onboarding_Tasks__r)
            FROM Employee__c
        ];
    }
}