public class BackgroundCheckJob implements Queueable {
    private Id empId;

    public BackgroundCheckJob(Id empId) {
        this.empId = empId;
    }

    public void execute(QueueableContext context) {
        Employee__c emp = [
            SELECT Name, PAN_Number__c, Criminal_Record__c, Address_Verified__c,
                   Last_Employment_End__c, Joining_Date__c
            FROM Employee__c
            WHERE Id = :empId
        ];

        Map<String, Object> result = BackgroundCheckSimulator.evaluate(emp);
        emp.Background_Check_Status__c = (String) result.get('status');
        emp.Background_Flags__c = String.join((List<String>) result.get('flags'), '; ');
        update emp;
    }
}