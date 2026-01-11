/**
 * @description Lightning Type backing class for ASA Add Item
 * Holds add item data as JSON string
 * Used with Agentforce and Enhanced Chat
 * 
 * JSON Format Expected:
 * {
 *   "title": "Select Your Products",  // Optional, for multiple mode
 *   "type": "single",  // or "multiple"
 *   "addText": "Add To Cart",
 *   "items": [
 *     {
 *       "name": "Product Name",
 *       "description": "Product description",  // Optional
 *       "defaultQuantity": 1
 *     }
 *   ]
 * }
 * 
 * Test Modes:
 * - {"mode": "test-single"} - auto-populates single item test data
 * - {"mode": "test-multiple"} - auto-populates multiple items test data
 */
@JsonAccess(serializable='always' deserializable='always')
global class AsaAddItemData {
    
    @AuraEnabled
    global String addItemJSON;
    
    /**
     * Constructor with JSON string
     */
    global AsaAddItemData(String addItemJSON) {
        this.addItemJSON = addItemJSON;
    }
    
    /**
     * Default constructor
     */
    global AsaAddItemData() {
        this.addItemJSON = '';
    }
}