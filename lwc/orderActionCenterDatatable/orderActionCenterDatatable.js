import LightningDatatable from 'lightning/datatable';
import statusTemplate from './statusTemplate.html';
export default class OrderActionCenterDatatable extends LightningDatatable{
    
    static customTypes = {
            customStatus: {
                template: statusTemplate,
                standardCellLayout: true,
                typeAttributes: ['value']
            }
        };

}