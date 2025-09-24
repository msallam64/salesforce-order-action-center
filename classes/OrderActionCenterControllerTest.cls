/**
 * @author              : Mohamed Sallam
 * @description         : Test class for OrderActionCenterController
 * @created Date        : 2025-09-16
 * @last modified       : 2025-09-18
 * @modification log    : 
 * Ver   Date         Author            Modification
 * 1.0   2025-09-16   Mohamed Sallam    Initial Version
 * 1.1   2025-09-18   Mohamed Sallam    Updated to support date filter & pagination
 */
@IsTest
private class OrderActionCenterControllerTest {

    private static Map<String, Id> setupData() {
        Map<String, Id> ids = new Map<String, Id>();

        Account acc = new Account(Name = 'TESTACC');
        insert acc;
        ids.put('accountId', acc.Id);

        Consignee__c consignee = new Consignee__c(
            Name = 'Test Consignee',
            Account__c = acc.Id
        );
        insert consignee;
        ids.put('consigneeId', consignee.Id);

        Contact cons = new Contact(LastName = 'Buyer', Email = 'buyer@example.com', AccountId = acc.Id);
        insert cons;
        ids.put('contactId', cons.Id);

        List<Sales_Order__c> orders = new List<Sales_Order__c>{
            new Sales_Order__c(
                Name = 'SO-NEW-001',
                Account__c = acc.Id,
                Consignee__c = consignee.Id,
                Order_Status_Universal__c = 'New Order'
            ),
            new Sales_Order__c(
                Name = 'SO-PREP-001',
                Account__c = acc.Id,
                Consignee__c = consignee.Id,
                Order_Status_Universal__c = 'Order Being Prepared'
            ),
            new Sales_Order__c(
                Name = 'SO-DELIV-001',
                Account__c = acc.Id,
                Consignee__c = consignee.Id,
                Order_Status_Universal__c = 'Out for Delivery'
            ),
            new Sales_Order__c(
                Name = 'SO-DONE-001',
                Account__c = acc.Id,
                Consignee__c = consignee.Id,
                Order_Status_Universal__c = 'Order Delivered'
            ),
            new Sales_Order__c(
                Name = 'SO-HOLD-001',
                Account__c = acc.Id,
                Consignee__c = consignee.Id,
                Order_Status_Universal__c = 'Order On Hold',
                On_Hold_Reason__c = 'Pending Confirmation'
            )
        };
        insert orders;

        return ids;
    }

    @IsTest
    static void test_counts_and_lists_withInjectedAccount() {
        Map<String, Id> ids = setupData();

        Test.startTest();
        OrderActionCenterController.testAccountId = ids.get('accountId');

        // ✅ Pass nulls for date filter
        Map<String, Integer> counts = OrderActionCenterController.getOrderCounts(null, null);
        System.assertNotEquals(null, counts, 'Counts map should not be null');
        System.assertEquals(1, counts.get('NewOrders'), 'New Orders count');
        System.assertEquals(1, counts.get('BeingPrepared'), 'Being Prepared count');
        System.assertEquals(1, counts.get('InDelivery'), 'In Delivery count');
        System.assertEquals(1, counts.get('Delivered'), 'Delivered count');
        System.assertEquals(1, counts.get('PendingConfirmation'), 'Pending Confirmation count');

        Integer total = 5;
        System.assertEquals(total, counts.get('AddressValidation'), 'Address Validation count == total');
        System.assertEquals(total, counts.get('DuplicateOrders'), 'Duplicate Orders count == total');

        // ✅ Test pagination with pageSize 10, pageNumber 1
        List<Sales_Order__c> newOrders = OrderActionCenterController.getOrdersByCategory('NewOrders', null, null, 10, 1);
        System.assertEquals(1, newOrders.size(), 'List: New Orders');

        List<Sales_Order__c> prep = OrderActionCenterController.getOrdersByCategory('BeingPrepared', null, null, 10, 1);
        System.assertEquals(1, prep.size(), 'List: Being Prepared');

        List<Sales_Order__c> outForDelivery = OrderActionCenterController.getOrdersByCategory('InDelivery', null, null, 10, 1);
        System.assertEquals(1, outForDelivery.size(), 'List: In Delivery');

        List<Sales_Order__c> delivered = OrderActionCenterController.getOrdersByCategory('Delivered', null, null, 10, 1);
        System.assertEquals(1, delivered.size(), 'List: Delivered');

        List<Sales_Order__c> pendingConf = OrderActionCenterController.getOrdersByCategory('PendingConfirmation', null, null, 10, 1);
        System.assertEquals(1, pendingConf.size(), 'List: Pending Confirmation');

        List<Sales_Order__c> addressVal = OrderActionCenterController.getOrdersByCategory('AddressValidation', null, null, 10, 1);
        System.assertEquals(total, addressVal.size(), 'List: Address Validation returns all account orders');

        List<Sales_Order__c> duplicates = OrderActionCenterController.getOrdersByCategory('DuplicateOrders', null, null, 10, 1);
        System.assertEquals(total, duplicates.size(), 'List: Duplicate Orders returns all account orders');

        Test.stopTest();
    }

    @IsTest
    static void test_returnsEmpty_whenNoAccount() {
        Test.startTest();
        // ✅ getOrderCounts with nulls
        Map<String, Integer> counts = OrderActionCenterController.getOrderCounts(null, null);
        System.assertEquals(true, counts.isEmpty(), 'Counts should be empty when no account is resolved');

        // ✅ getOrdersByCategory with nulls and pagination
        List<Sales_Order__c> anyList = OrderActionCenterController.getOrdersByCategory('NewOrders', null, null, 10, 1);
        System.assertEquals(0, anyList.size(), 'List should be empty when no account is resolved');
        Test.stopTest();
    }
}
