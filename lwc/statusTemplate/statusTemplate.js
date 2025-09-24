import { LightningElement, api } from 'lwc';

export default class StatusTemplate extends LightningElement {
    @api value;

    get badgeClass() {
        switch(this.value) {
            case 'New Order':
                return 'status-badge blue';
            case 'Order Being Prepared':
                return 'status-badge yellow';
            case 'Out for Delivery':
                return 'status-badge purple';
            case 'Order Delivered':
                return 'status-badge green';
            case 'Order On Hold':
                return 'status-badge orange';
            default:
                return 'status-badge gray';
        }
    }

}