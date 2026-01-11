@IsTest
public class ProductSearchAPITest {
    
    @IsTest
    static void testSearchProducts_Success() {
        // Test data
        ProductSearchAPI.SearchInput input = new ProductSearchAPI.SearchInput();
        input.searchQuery = 'lightings';
        
        List<ProductSearchAPI.SearchInput> inputs = new List<ProductSearchAPI.SearchInput>{input};
        
        // Mock HTTP response
        String mockResponse = '{"results":[{"data":{"id":"123","title":"Test Product","image_url":"https://example.com/image.jpg","leaderSku":"SKU123","description":"Test description","salePriceMax":99.99,"group_ids":["group1","group2"]}}]}';
        
        Test.setMock(HttpCalloutMock.class, new ProductSearchMock(200, mockResponse));
        
        // Execute the method
        Test.startTest();
        List<ProductSearchAPI.SearchOutput> outputs = ProductSearchAPI.SearchProducts(inputs);
        Test.stopTest();
        
        // Assertions
        System.assertEquals(1, outputs.size(), 'Should return one output');
        System.assertEquals(true, outputs[0].success, 'Should be successful');
        System.assertEquals('', outputs[0].errorMessage, 'Should have no error message');
        System.assertEquals(1, outputs[0].products.size(), 'Should return one product');
        
        productSearchAPI.ProductRecord product = outputs[0].products[0];
        System.assertEquals('123', product.id, 'Product ID should match');
        System.assertEquals('Test Product', product.title, 'Product title should match');
        System.assertEquals('https://example.com/image.jpg', product.imageUrl, 'Image URL should match');
        System.assertEquals('SKU123', product.leaderSku, 'Leader SKU should match');
        System.assertEquals('Test description', product.description, 'Description should match');
        System.assertEquals(99.99, product.salePriceMax, 'Sale price should match');
        System.assertEquals(2, product.groupIds.size(), 'Should have 2 group IDs');
    }
    
    @IsTest
    static void testSearchProducts_HTTPError() {
        // Test data
        ProductSearchAPI.SearchInput input = new ProductSearchAPI.SearchInput();
        input.searchQuery = 'lightings';
        
        List<ProductSearchAPI.SearchInput> inputs = new List<ProductSearchAPI.SearchInput>{input};
        
        // Mock HTTP error response
        Test.setMock(HttpCalloutMock.class, new ProductSearchMock(404, 'Not Found'));
        
        // Execute the method
        Test.startTest();
        List<ProductSearchAPI.SearchOutput> outputs = ProductSearchAPI.SearchProducts(inputs);
        Test.stopTest();
        
        // Assertions
        System.assertEquals(1, outputs.size(), 'Should return one output');
        System.assertEquals(false, outputs[0].success, 'Should not be successful');
        System.assert(outputs[0].errorMessage.contains('HTTP Error: 404'), 'Should contain HTTP error message');
        System.assertEquals(0, outputs[0].products.size(), 'Should return no products');
    }
    
    @IsTest
    static void testSearchProducts_Exception() {
        // Test data
        ProductSearchAPI.SearchInput input = new ProductSearchAPI.SearchInput();
        input.searchQuery = 'lightings';
        
        List<ProductSearchAPI.SearchInput> inputs = new List<ProductSearchAPI.SearchInput>{input};
        
        // Mock exception response
        Test.setMock(HttpCalloutMock.class, new ProductSearchMockExceptionTest());
        
        // Execute the method
        Test.startTest();
        List<ProductSearchAPI.SearchOutput> outputs = ProductSearchAPI.SearchProducts(inputs);
        Test.stopTest();
        
        // Assertions
        System.assertEquals(1, outputs.size(), 'Should return one output');
        System.assertEquals(false, outputs[0].success, 'Should not be successful');
        System.assert(outputs[0].errorMessage.contains('Exception:'), 'Should contain exception message');
        System.assertEquals(0, outputs[0].products.size(), 'Should return no products');
    }
    
    // Mock class for HTTP callouts
    public class ProductSearchMock implements HttpCalloutMock {
        private Integer statusCode;
        private String responseBody;
        
        public ProductSearchMock(Integer statusCode, String responseBody) {
            this.statusCode = statusCode;
            this.responseBody = responseBody;
        }
        
        public HttpResponse respond(HttpRequest request) {
            HttpResponse response = new HttpResponse();
            response.setStatusCode(statusCode);
            response.setBody(responseBody);
            return response;
        }
    }
    
    // Mock class that throws exception
    public class ProductSearchMockExceptionTest implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest request) {
            throw new CalloutException('Test exception');
        }
    }
}