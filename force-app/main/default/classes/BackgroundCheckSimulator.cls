public class BackgroundCheckSimulator {
    public static Map<String, Object> evaluate(Employee__c emp) {
        List<String> flags = new List<String>();
        String status = 'Verified';

        if (emp.Criminal_Record__c) {
            status = 'Failed';
            flags.add('Criminal record found');
        }

        if (String.isBlank(emp.PAN_Number__c) || emp.PAN_Number__c.length() < 10) {
            status = 'Pending';
            flags.add('Invalid PAN');
        }

        if (!emp.Address_Verified__c) {
            status = 'Pending';
            flags.add('Address not verified');
        }

        if (emp.Last_Employment_End__c != null && emp.Joining_Date__c != null) {
            Integer gap = emp.Joining_Date__c.monthsBetween(emp.Last_Employment_End__c);
            if (gap > 6) {
                flags.add('Employment gap > 6 months');
            }
        }

        return new Map<String, Object>{
            'status' => status,
            'flags' => flags
        };
    }
}