/**
 * @author              : Mohamed Sallam
 * @description         : provides methods to manage and process actions related to orders within the Action Center.
 * @created Date        : 2025-09-16
 * @last modified       : 2025-09-18
 * @modification log    : 
 * Ver   Date         Author            Modification
 * 1.0   2025-09-16   Mohamed Sallam    Initial Version
 * 1.1   2025-09-18   Mohamed Sallam    Added pagination and date filtering
 */
public without sharing class OrderActionCenterController {


    @TestVisible private static Id testAccountId;

    private static Id getUserAccountId() {
        if (testAccountId != null) return testAccountId;

        User u = [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (u.ContactId != null) {
            Contact c = [SELECT AccountId FROM Contact WHERE Id = :u.ContactId LIMIT 1];
            return c.AccountId;
        }
        return null;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getOrderCounts(DateTime startDate, DateTime endDate) {
        Id accountId = getUserAccountId();
        if (accountId == null) return new Map<String, Integer>();

        Map<String, Integer> counts = new Map<String, Integer>();

        String dateFilter = '';
        if (startDate != null) dateFilter += ' AND CreatedDate >= :startDate';
        if (endDate != null) dateFilter += ' AND CreatedDate <= :endDate';

        counts.put('TotalOrders', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId ' + dateFilter
        ));
        counts.put('NewOrders', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = \'New Order\' ' + dateFilter
        ));
        counts.put('BeingPrepared', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = \'Order Being Prepared\' ' + dateFilter
        ));
        counts.put('InDelivery', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = \'Out for Delivery\' ' + dateFilter
        ));
        counts.put('Delivered', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = \'Order Delivered\' ' + dateFilter
        ));
        counts.put('PendingConfirmation', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = \'Order On Hold\' AND On_Hold_Reason__c = \'Pending Confirmation\' ' + dateFilter
        ));
        counts.put('AddressValidation', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId ' + dateFilter
        ));
        counts.put('DuplicateOrders', Database.countQuery(
            'SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId ' + dateFilter
        ));

        return counts;
    }

    @AuraEnabled
    public static List<Sales_Order__c> getOrdersByCategory(
        String categoryKey, 
        DateTime startDate, 
        DateTime endDate,
        Integer pageSize,
        Integer pageNumber
    ) {
        Id accountId = getUserAccountId();
        if (accountId == null) return new List<Sales_Order__c>();

        Integer offsetVal = ((pageNumber != null ? pageNumber : 1) - 1) * (pageSize != null ? pageSize : 10);

        String soql = 'SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c ' +
                        'FROM Sales_Order__c WHERE Account__c = :accountId';

        if (categoryKey == 'NewOrders') {
            soql += ' AND Order_Status_Universal__c = \'New Order\'';
        } else if (categoryKey == 'BeingPrepared') {
            soql += ' AND Order_Status_Universal__c = \'Order Being Prepared\'';
        } else if (categoryKey == 'InDelivery') {
            soql += ' AND Order_Status_Universal__c = \'Out for Delivery\'';
        } else if (categoryKey == 'Delivered') {
            soql += ' AND Order_Status_Universal__c = \'Order Delivered\'';
        } else if (categoryKey == 'PendingConfirmation') {
            soql += ' AND Order_Status_Universal__c = \'Order On Hold\' AND On_Hold_Reason__c = \'Pending Confirmation\'';
        }
        // AddressValidation / DuplicateOrders = no extra filter for now

        if (startDate != null) soql += ' AND CreatedDate >= :startDate';
        if (endDate != null) soql += ' AND CreatedDate <= :endDate';

        soql += ' ORDER BY CreatedDate DESC LIMIT :pageSize OFFSET :offsetVal';

        return Database.query(soql);
    }

    // @AuraEnabled(cacheable=true)
    // public static Map<String, Integer> getOrderCounts() {
    //     Id accountId = getUserAccountId();
    //     if (accountId == null) return new Map<String, Integer>();

    //     Map<String, Integer> counts = new Map<String, Integer>();

    //     Integer total = [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId];
    //     counts.put('TotalOrders', total);

    //     counts.put('NewOrders', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'New Order']);
    //     counts.put('BeingPrepared', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order Being Prepared']);
    //     counts.put('InDelivery', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Out for Delivery']);
    //     counts.put('Delivered', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order Delivered']);

    //     counts.put('AddressValidation', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId]); //AND Requires_Address_Validation__c = true]);
    //     counts.put('PendingConfirmation', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order On Hold' AND On_Hold_Reason__c = 'Pending Confirmation']);
    //     counts.put('DuplicateOrders', [SELECT COUNT() FROM Sales_Order__c WHERE Account__c = :accountId]); //AND Is_Duplicate__c = true]);

    //     return counts;
    // }

    // @AuraEnabled
    // public static List<Sales_Order__c> getOrdersByCategory(String categoryKey) {
    //     Id accountId = getUserAccountId();
    //     if (accountId == null) return new List<Sales_Order__c>();

    //     if(categoryKey == 'NewOrders') {
    //         return [SELECT Id, Name, Consignee__r.Name , Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'New Order' LIMIT 100];
    //     } else if(categoryKey == 'BeingPrepared') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order Being Prepared' LIMIT 100];
    //     } else if(categoryKey == 'InDelivery') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Out for Delivery' LIMIT 100];
    //     } else if(categoryKey == 'Delivered') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order Delivered' LIMIT 100];
    //     } else if(categoryKey == 'AddressValidation') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId]; //AND Requires_Address_Validation__c = true LIMIT 100];
    //     } else if(categoryKey == 'PendingConfirmation') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId AND Order_Status_Universal__c = 'Order On Hold' AND On_Hold_Reason__c = 'Pending Confirmation' LIMIT 100];
    //     } else if(categoryKey == 'DuplicateOrders') {
    //         return [SELECT Id, Name, Consignee__r.Name, Order_Date__c, CreatedDate, Order_Status_Universal__c FROM Sales_Order__c WHERE Account__c = :accountId]; //AND Is_Duplicate__c = true LIMIT 100];
    //     }
    //     return new List<Sales_Order__c>();
    // }
}