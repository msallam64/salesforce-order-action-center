import { LightningElement, wire, track } from 'lwc';

import getOrderCounts from '@salesforce/apex/OrderActionCenterController.getOrderCounts';   
import getOrdersByCategory from '@salesforce/apex/OrderActionCenterController.getOrdersByCategory';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import SALES_ORDER_OBJECT from '@salesforce/schema/Sales_Order__c';
import ORDER_STATUS_FIELD from '@salesforce/schema/Sales_Order__c.Order_Status_Universal__c';


export default class OrderActionCenter extends LightningElement {

        categoryLabels = {
        NewOrders: 'New Orders',
        BeingPrepared: 'Being Prepared Orders',
        InDelivery: 'In Delivery Orders',
        Delivered: 'Delivered Orders',
        AddressValidation: 'Orders Requiring Address Validation',
        PendingConfirmation: 'Orders Pending Confirmation',
        DuplicateOrders: 'Duplicate Orders'
    };

    @track startDate;
    @track endDate;
    @track applyDateFilterMode = false;

    @track counts = {};
    @track orders = [];
    @track selectedCategory;
    @track isLoading = false;
    @track selectedTitle;

    // Pagination
    @track totalRecords = 0;
    @track pageSize = 5;
    @track currentPage = 1;
    @track totalPages = 1;
    pageSizeOptions = [
        { label: '5', value: '5' },
        { label: '10', value: '10' },
        { label: '20', value: '20' },
        { label: '50', value: '50' }
    ];

    picklistMap = {};

    @wire(getObjectInfo, { objectApiName: SALES_ORDER_OBJECT })
    objectInfo;

    @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: ORDER_STATUS_FIELD })
    wiredPicklist({ data, error }) {
        if (data) {
            this.picklistMap = {};
            data.values.forEach(item => {
                this.picklistMap[item.value] = item.label;
            });
        } else if (error) {
            console.error(error);
        }
    }

    connectedCallback() {
        this.refreshCounts().then(() => {
            this.selectedCategory = 'NewOrders';
            this.selectedTitle = this.categoryLabels.NewOrders;
            //this.refreshCounts();
            this.loadOrders();
        });
    }


    // Refresh counts (with or without date filter)
    refreshCounts() {
        return getOrderCounts({
            startDate: this.applyDateFilterMode ? this.startDate : null,
            endDate: this.applyDateFilterMode ? this.endDate : null
        })
        .then(data => {
            this.counts = data;
            this.totalRecords = data.TotalOrders || 0;
            if (this.selectedCategory) {
                const catCount = data[this.selectedCategory] || 0;
                this.totalPages = Math.ceil(catCount / this.pageSize);
                this.currentPage = 1;
            }
        })
        .catch(error => {
            console.error(error);
        });
    }

    handleTileClick(event) {
        const category = event.currentTarget.dataset.key;
        this.selectedCategory = category;
        this.selectedTitle = this.categoryLabels[category];
        this.currentPage = 1;
        this.loadOrders();
    }

    loadOrders() {
        if (!this.selectedCategory) return;
        this.isLoading = true;

        getOrdersByCategory({
            categoryKey: this.selectedCategory,
            startDate: this.applyDateFilterMode ? this.startDate : null,
            endDate: this.applyDateFilterMode ? this.endDate : null,
            pageSize: this.pageSize,
            pageNumber: this.currentPage
        })
        .then(result => {
            this.orders = result.map(o => ({
                ...o,
                recordUrl: `${window.location.origin}/selfservice/s/sales-order/${o.Id}/${o.Name}`,
                ConsigneeName: o.Consignee__r ? o.Consignee__r.Name : '',
                StatusLabel: this.picklistMap[o.Order_Status_Universal__c] || o.Order_Status_Universal__c
            }));

            const catCount = this.counts[this.selectedCategory] || 0;
            this.totalPages = Math.ceil(catCount / this.pageSize);
        })
        .finally(() => { this.isLoading = false; });
    }

    nextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.loadOrders();
        }
    }

    prevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.loadOrders();
        }
    }
    get disablePrev() {
        return this.currentPage === 1;
    }

    get disableNext() {
        return this.currentPage === this.totalPages || this.totalPages === 0;
    }


    handlePageSizeChange(event) {
        this.pageSize = parseInt(event.detail.value, 10);
        this.currentPage = 1;
        this.loadOrders();
    }

    // Reset list
    // handleClose() {
    //     this.orders = [];
    //     this.selectedCategory = null;
    //     this.selectedTitle = null;
    // }

    // Date input handlers
    handleDateChange(event) {
        if (event.target.label === 'Start Date') {
            this.startDate = event.target.value;
        } else if (event.target.label === 'End Date') {
            this.endDate = event.target.value;
        }
    }

    // Apply filter → enable filter mode
    applyDateFilter() {
        this.applyDateFilterMode = true;
        const start = this.formatToDateTime(this.startDate, false);
        const end = this.formatToDateTime(this.endDate, true);

        this.currentPage = 1; // reset page on filter
        this.refreshCounts(start, end);
        if (this.selectedCategory) {
            this.loadOrders();
        }
    }

    // Clear filter → reset
    clearDateFilter() {
        this.startDate = null;
        this.endDate = null;
        this.applyDateFilterMode = false;
        this.currentPage = 1; // reset page on filter
        this.refreshCounts();
        if (this.selectedCategory) {
            this.loadOrders(this.selectedCategory);
        }
    }

    formatToDateTime(dateString, isEnd = false) {
        if (!dateString) return null;
        // Add time portion: start of day or end of day
        return isEnd ? `${dateString}T23:59:59.000Z` : `${dateString}T00:00:00.000Z`;
    }

    get hasOrders() {
        return this.orders && this.orders.length > 0;
    }

    get columns() {
        return [
            {
                label: 'Order ID',
                fieldName: 'recordUrl',
                type: 'url',
                typeAttributes: { label: { fieldName: 'Name' }, target: '_blank' }
            },
            { label: 'Customer', fieldName: 'ConsigneeName', type: 'text' },
            { label: 'Date', fieldName: 'CreatedDate', type: 'date' },
            {
                label: 'Status',
                fieldName: 'StatusLabel',
                type: 'customStatus' 
            },
            {
                type: 'action',
                typeAttributes: {
                    rowActions: [
                        { label: 'View Details', name: 'view' }
                    ]
                }
            }
        ];
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'view') {
            this.navigateToRecord(row);
        }
    }

    navigateToRecord(row) {
        const url = `${window.location.origin}/selfservice/s/sales-order/${row.Id}/${row.Name}`;
        window.open(url, "_blank");
    }

}