import { LightningElement, track } from 'lwc';
import getEmployees from '@salesforce/apex/EmployeeController.getEmployees';
import runBackgroundCheck from '@salesforce/apex/BackgroundCheckService.runBackgroundCheck';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class EmployeeOnboardingDashboard extends LightningElement {
  @track employees = [];
  @track isLoading = false;
  @track searchKey = '';
  @track statusFilter = 'All';
  @track isDarkMode = false;

  get themeClass() {
    return this.isDarkMode ? 'dashboard-wrapper dark-theme' : 'dashboard-wrapper light-theme';
  }

  get themeLabel() {
    return this.isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode';
  }

  toggleTheme() {
    this.isDarkMode = !this.isDarkMode;
  }

  statusOptions = [
    { label: 'All', value: 'All' },
    { label: 'Verified', value: 'Verified' },
    { label: 'Pending', value: 'Pending' },
    { label: 'Failed', value: 'Failed' }
  ];

  connectedCallback() {
    this.loadEmployees();
  }

  loadEmployees() {
    getEmployees({ searchKey: this.searchKey, statusFilter: this.statusFilter })
      .then(data => {
        this.employees = data.map(emp => {
          const total = emp.completed + emp.inProgress + emp.notStarted;
          const progress = total > 0 ? Math.round((emp.completed / total) * 100) : 0;
          const showProgress = emp.BackgroundCheckStatus === 'Verified';

          return {
            ...emp,
            progress,
            showProgress,
            completedLabel: `Completed(${emp.completed})`,
            inProgressLabel: `In Progress(${emp.inProgress})`,
            notStartedLabel: `Not Started(${emp.notStarted})`,
            statusClass: this.getStatusClass(emp.BackgroundCheckStatus),
            displayFlags: this.getDisplayFlags(emp.BackgroundCheckStatus, emp.BackgroundFlags)
          };
        });
      })
      .catch(error => {
        console.error('Error loading employees:', error);
        this.showToast('Error', 'Failed to load employees', 'error');
      });
  }

  handleSearchChange(event) {
    this.searchKey = event.target.value;
    this.loadEmployees();
  }

  handleStatusChange(event) {
    this.statusFilter = event.detail.value;
    this.loadEmployees();
  }

  handleBackgroundCheck(event) {
    const empId = event.target.dataset.id;
    this.isLoading = true;

    runBackgroundCheck({ employeeId: empId })
      .then(result => {
        this.isLoading = false;
        const status = result.status;
        const flags = this.getDisplayFlags(status, result.flags);

        const variant = status === 'Verified' ? 'success' :
                        status === 'Pending' ? 'warning' : 'error';

        this.showToast(`Background Check: ${status}`, `Flags: ${flags}`, variant);
        this.loadEmployees();
      })
      .catch(error => {
        this.isLoading = false;
        console.error('Background check error:', error);
        this.showToast('Error', 'Background check failed', 'error');
      });
  }

  getDisplayFlags(status, flags) {
    if (status === 'Verified') {
      return 'No issues found';
    }
    return flags && flags.trim() !== '' ? flags : 'Issues not specified';
  }

  showToast(title, message, variant) {
    this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
  }

  getStatusClass(status) {
    return status === 'Verified' ? 'slds-theme_success' :
           status === 'Pending' ? 'slds-theme_warning' :
           'slds-theme_error';
  }
}