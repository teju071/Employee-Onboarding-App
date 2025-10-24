public class EmployeeOnboardingService {

    public static void bulkCreateTasks(List<Employee__c> employees) {
        List<Onboarding_Task__c> tasksToInsert = new List<Onboarding_Task__c>();

        for (Employee__c emp : employees) {
            tasksToInsert.addAll(generateTasksForEmployee(emp));
        }

        try {
            insert tasksToInsert;
        } catch (DmlException e) {
            System.debug('Error inserting tasks: ' + e.getMessage());
        }
    }

    private static List<Onboarding_Task__c> generateTasksForEmployee(Employee__c emp) {
        List<Onboarding_Task__c> tasks = new List<Onboarding_Task__c>();

        tasks.add(new Onboarding_Task__c(
            Name = 'Create Email ID',
            Status__c = 'Not Started',
            Related_Employee__c = emp.Id
        ));

        tasks.add(new Onboarding_Task__c(
            Name = 'Assign Laptop',
            Status__c = 'Not Started',
            Related_Employee__c = emp.Id
        ));

        tasks.add(new Onboarding_Task__c(
            Name = 'Orientation Session',
            Status__c = 'Not Started',
            Related_Employee__c = emp.Id
        ));

        return tasks;
    }
}