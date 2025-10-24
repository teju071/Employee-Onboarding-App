public with sharing class EmployeeController {

    // 🔹 HR Dashboard: Get filtered employees with task counts
    @AuraEnabled(cacheable=true)
    public static List<EmployeeWrapper> getEmployees(String searchKey, String statusFilter, String departmentFilter) {
        String key = '%' + searchKey + '%';
        String status = statusFilter != 'All' ? statusFilter : null;
        String dept = departmentFilter != 'All' ? departmentFilter : null;

        String query = 'SELECT Id, Name, Employee_ID__c, Joining_Date__c, Background_Check_Status__c, Department__c FROM Employee__c WHERE Name LIKE :key';
        if (status != null) query += ' AND Background_Check_Status__c = :status';
        if (dept != null) query += ' AND Department__c = :dept';

        List<Employee__c> employees = Database.query(query);
        List<EmployeeWrapper> wrapped = new List<EmployeeWrapper>();

        for (Employee__c emp : employees) {
            Integer completed = getTaskCount(emp.Id, 'Completed');
            Integer inProgress = getTaskCount(emp.Id, 'In Progress');
            Integer notStarted = getTaskCount(emp.Id, 'Not Started');

            wrapped.add(new EmployeeWrapper(emp, completed, inProgress, notStarted));
        }

        return wrapped;
    }

    // 🔹 Helper method to count tasks by status
    private static Integer getTaskCount(Id empId, String status) {
        Integer count = [SELECT COUNT() FROM Onboarding_Task__c WHERE Related_Employee__c = :empId AND Status__c = :status];
        return count;
    }

    // 🔹 Wrapper class for HR dashboard
    public class EmployeeWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String EmployeeId;
        @AuraEnabled public Date JoiningDate;
        @AuraEnabled public String BackgroundCheckStatus;
        @AuraEnabled public String Department;
        @AuraEnabled public Integer completed;
        @AuraEnabled public Integer inProgress;
        @AuraEnabled public Integer notStarted;

        public EmployeeWrapper(Employee__c emp, Integer c, Integer p, Integer n) {
            this.Id = emp.Id;
            this.Name = emp.Name;
            this.EmployeeId = emp.Employee_ID__c;
            this.JoiningDate = emp.Joining_Date__c;
            this.BackgroundCheckStatus = emp.Background_Check_Status__c;
            this.Department = emp.Department__c;
            this.completed = c;
            this.inProgress = p;
            this.notStarted = n;
        }
    }

    // 🔹 Employee Dashboard: Get logged-in employee info
    @AuraEnabled(cacheable=true)
    public static Employee__c getEmployeeInfo() {
        return [SELECT Id, Name, Email__c FROM Employee__c WHERE Email__c = :UserInfo.getUserEmail() LIMIT 1];
    }

    // 🔹 Employee Dashboard: Get tasks assigned to employee
    @AuraEnabled(cacheable=true)
    public static List<Onboarding_Task__c> getEmployeeTasks(Id employeeId) {
        return [SELECT Id, Name, Status__c FROM Onboarding_Task__c WHERE Related_Employee__c = :employeeId];
    }

    // 🔹 Employee Dashboard: Contact HR via email
    @AuraEnabled
    public static void sendEmailToHR(Id employeeId) {
        Employee__c emp = [SELECT Name, Email__c FROM Employee__c WHERE Id = :employeeId];
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { 'hr@bubbeforce.com' }); // Replace with actual HR email
        mail.setSubject('Employee Contact Request');
        mail.setPlainTextBody('Employee ' + emp.Name + ' has requested to contact HR.');
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }

    // 🔧 Placeholder to fix missing reference
    @AuraEnabled
    public static List<String> getEmployeeLeaks() {
        return new List<String>{ 'No leaks found' };
    }

    // 🔧 Placeholder to fix missing reference
    @AuraEnabled
    public static List<String> searchInternalTCHR(String keyword) {
        return new List<String>{ 'No results for: ' + keyword };
    }
}
