public with sharing class BackgroundCheckService {
    @AuraEnabled
    public static Map<String, String> runBackgroundCheck(Id employeeId) {
        Employee__c emp = [
            SELECT Id, PAN_Number__c, Criminal_Record__c, Address_Verified__c,
                   Last_Employment_End__c, Joining_Date__c
            FROM Employee__c
            WHERE Id = :employeeId
        ];

        Map<String, Object> result = BackgroundCheckSimulator.evaluate(emp);
        emp.Background_Check_Status__c = (String) result.get('status');
        emp.Background_Flags__c = String.join((List<String>) result.get('flags'), '; ');
        update emp;

        return new Map<String, String>{
            'status' => emp.Background_Check_Status__c,
            'flags' => emp.Background_Flags__c
        };
    }
}