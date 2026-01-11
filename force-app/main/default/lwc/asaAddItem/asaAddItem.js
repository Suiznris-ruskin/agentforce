/**
 * @description ASA Add Item Component
 * Displays items with quantity selectors and add to cart functionality
 * Supports single and multiple item modes
 * Receives data from Flow via Lightning Type
 */
import { LightningElement, api, track } from 'lwc';

export default class AsaAddItem extends LightningElement {
    @api value; // Receives AsaAddItemData object from Lightning Type
    
    @track title = '';
    @track type = 'single'; // 'single' or 'multiple'
    @track addText = 'Add To Cart';
    @track items = [];
    @track errorMessage = '';
    
    /**
     * Lifecycle hook - parses JSON data from Flow
     */
    connectedCallback() {
        try {
            if (this.value && this.value.addItemJSON) {
                const data = JSON.parse(this.value.addItemJSON);
                
                // Handle test modes
                if (data.mode === 'test-single') {
                    this.type = 'single';
                    this.addText = 'Add To Cart';
                    this.items = [
                        {
                            name: 'Product Name Here',
                            description: 'Product description goes here with some details about the item',
                            quantity: 1
                        }
                    ];
                    console.log('ASA Add Item: Loaded test-single mode');
                } else if (data.mode === 'test-multiple') {
                    this.title = 'Select Your Products';
                    this.type = 'multiple';
                    this.addText = 'Add To Cart';
                    this.items = [
                        {
                            name: 'Product Name 1',
                            description: 'First product with a longer description to show how it wraps and displays multiple lines of text',
                            quantity: 2
                        },
                        {
                            name: 'Product Name 2',
                            description: 'Second product with a shorter description',
                            quantity: 0
                        }
                    ];
                    console.log('ASA Add Item: Loaded test-multiple mode');
                } else {
                    // Normal mode - use provided data
                    this.title = data.title || '';
                    this.type = data.type || 'single';
                    this.addText = data.addText || 'Add To Cart';
                    
                    if (data.items && Array.isArray(data.items) && data.items.length > 0) {
                        this.items = data.items.map(item => ({
                            name: item.name || '',
                            description: item.description || '',
                            quantity: item.defaultQuantity || 0
                        }));
                        console.log(`ASA Add Item: Loaded ${this.type} mode with ${this.items.length} items`);
                    } else {
                        this.errorMessage = 'No items provided';
                        console.log('ASA Add Item: No items in data');
                    }
                }
            } else {
                this.errorMessage = 'No data provided';
                console.log('ASA Add Item: No value provided');
            }
        } catch (error) {
            console.error('ASA Add Item error parsing data:', error.message);
            this.errorMessage = 'Error loading items';
        }
    }
    
    /**
     * Check if component is in single mode
     */
    get isSingleMode() {
        return this.type === 'single';
    }
    
    /**
     * Check if component is in multiple mode
     */
    get isMultipleMode() {
        return this.type === 'multiple';
    }
    
    /**
     * Check if title should be shown (multiple mode only, and if title exists)
     */
    get showTitle() {
        return this.isMultipleMode && this.title;
    }
    
    /**
     * Get single item (first item for single mode)
     */
    get singleItem() {
        if (this.items.length > 0) {
            return {
                ...this.items[0],
                index: 0,
                hasDescription: !!this.items[0].description
            };
        }
        return null;
    }
    
    /**
     * Get items with index for multiple mode
     */
    get multipleItems() {
        return this.items.map((item, index) => ({
            ...item,
            index: index,
            hasDescription: !!item.description,
            key: `item-${index}`
        }));
    }
    
    /**
     * Check if any item has quantity > 0 (to show/hide button)
     */
    get showAddButton() {
        return this.items.some(item => item.quantity > 0);
    }
    
    /**
     * Check if there are items
     */
    get hasItems() {
        return this.items.length > 0;
    }
    
    /**
     * Handle decrease quantity
     */
    handleDecrease(event) {
        const index = parseInt(event.currentTarget.dataset.index);
        if (this.items[index].quantity > 0) {
            this.items[index].quantity--;
            // Force re-render
            this.items = [...this.items];
        }
    }
    
    /**
     * Handle increase quantity
     */
    handleIncrease(event) {
        const index = parseInt(event.currentTarget.dataset.index);
        this.items[index].quantity++;
        // Force re-render
        this.items = [...this.items];
    }
    
    /**
     * Handle add to cart button click
     */
    handleAddToCart() {
        // Build message with items that have quantity > 0
        const itemsToAdd = this.items
            .filter(item => item.quantity > 0)
            .map(item => `${item.name} ${item.quantity}`)
            .join(', ');
        
        if (itemsToAdd) {
            const message = `${this.addText} ${itemsToAdd}`;
            this.sendMessage(message);
        }
    }
    
    /**
     * Send message to Agentforce
     */
    sendMessage(message) {
        console.log('=== sendMessage called ===');
        console.log('Message:', message);
        
        try {
            if (typeof embeddedservice_configuration !== 'undefined' && 
                embeddedservice_configuration.util && 
                embeddedservice_configuration.util.sendTextMessage) {
                
                console.log('Calling sendTextMessage...');
                embeddedservice_configuration.util.sendTextMessage(message)
                    .then(() => {
                        console.log('ASA Add Item: Successfully sent message:', message);
                    })
                    .catch((error) => {
                        console.error('ASA Add Item: Error sending message:', error);
                    });
            } else {
                console.warn('ASA Add Item: embeddedservice_configuration not available');
            }
        } catch (error) {
            console.error('ASA Add Item: Error in sendMessage:', error.message);
        }
    }
}