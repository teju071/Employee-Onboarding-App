import { LightningElement, track } from 'lwc';
import getEmployeeInfo from '@salesforce/apex/EmployeeController.getEmployeeInfo';
import getEmployeeTasks from '@salesforce/apex/EmployeeController.getEmployeeTasks';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EmployeeDashboard extends LightningElement {
    @track employee;
    @track tasks = [];
    @track progress = 0;

    connectedCallback() {
        getEmployeeInfo()
            .then(data => {
                this.employee = data;
                this.showWelcomeToast(data.Name);
                return getEmployeeTasks({ employeeId: data.Id });
            })
            .then(taskData => {
                this.tasks = taskData;
                this.calculateProgress();
            })
            .catch(error => {
                console.error('Error loading dashboard:', error);
            });
    }

    showWelcomeToast(name) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Welcome!',
            message: `Hi ${name}, your onboarding tasks are ready.`,
            variant: 'success'
        }));
    }

    calculateProgress() {
        const total = this.tasks.length;
        const completed = this.tasks.filter(t => t.Status__c === 'Completed').length;
        this.progress = total > 0 ? Math.floor((completed / total) * 100) : 0;
    }
}
