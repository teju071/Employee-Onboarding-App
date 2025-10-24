@isTest
public class BackgroundCheckTest {
    @isTest static void testSimulation() {
        Employee__c emp = new Employee__c(
            Name = 'Teju',
            PAN_Number__c = 'ABCDE1234F',
            Criminal_Record__c = false,
            Address_Verified__c = true,
            Last_Employment_End__c = Date.newInstance(2024, 1, 1),
            Joining_Date__c = Date.newInstance(2025, 1, 1)
        );
        insert emp;

        Test.startTest();
        System.enqueueJob(new BackgroundCheckJob(emp.Id));
        Test.stopTest();

        emp = [SELECT Background_Check_Status__c, Background_Flags__c FROM Employee__c WHERE Id = :emp.Id];
        System.assertEquals('Pending', emp.Background_Check_Status__c);
        System.assert(emp.Background_Flags__c.contains('Employment gap'));
    }
}