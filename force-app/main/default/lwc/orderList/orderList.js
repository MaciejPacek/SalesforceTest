import { LightningElement, wire } from 'lwc';
import getOrders from '@salesforce/apex/OrderController.getOrders';

const COLUMNS = [
    { label: 'Order', fieldName: 'Name', type: 'text' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    { label: 'Total', fieldName: 'Total_Amount__c', type: 'currency' },
    { label: 'Discount %', fieldName: 'Discount_Percent__c', type: 'number' },
    { label: 'Shipping Address', fieldName: 'Shipping_Address__c', type: 'text' }
];

export default class OrderList extends LightningElement {
    columns = COLUMNS;
    orders;
    error;

    @wire(getOrders)
    wiredOrders({ data, error }) {
        if (data) {
            this.orders = data;
            this.error = undefined;
        } else if (error) {
            this.error = error.body ? error.body.message : 'Unknown error';
            this.orders = undefined;
        }
    }
}
