public class ProductInfoSearch {
    
    // Wrapper class to hold product information
    public class ProductInfo {
        @InvocableVariable public String Id;
        @InvocableVariable public String Title;
        @InvocableVariable public String leaderSkuImage;
        @InvocableVariable public String url;
        @InvocableVariable public String description;
        @InvocableVariable public List<String> group_ids;
        
        public ProductInfo() {
            this.group_ids = new List<String>();
        }
    }
    
    // Input wrapper class for Flow
    public class SearchRequest {
        @InvocableVariable(required=true label='SearchQuery' description='Search term')
        public String searchQuery;
    }
    
    // Output wrapper class for Flow
    public class SearchResponse {
        @InvocableVariable public List<ProductInfo> products;
        @InvocableVariable public String status;
        @InvocableVariable public String errorMessage;
        
        public SearchResponse() {
            this.products = new List<ProductInfo>();
        }
    }
    
    @InvocableMethod(label='Get Product List' description='Search for products using Constructor.io API')
    public static List<SearchResponse> GetProductList(List<SearchRequest> requests) {
        List<SearchResponse> responses = new List<SearchResponse>();
        
        for (SearchRequest request : requests) {
            SearchResponse response = new SearchResponse();
            
            try {
                // Process the search query
                List<ProductInfo> queryResults = searchProducts(request.searchQuery);
                response.products.addAll(queryResults);
                response.status = 'Success';
                
            } catch (Exception e) {
                response.status = 'Error';
                response.errorMessage = e.getMessage();
                System.debug('Error in GetProductList: ' + e.getMessage());
            }
            
            responses.add(response);
        }
        
        return responses;
    }
    
    // Helper method to search products for a single query
    private static List<ProductInfo> searchProducts(String searchQuery) {
        List<ProductInfo> products = new List<ProductInfo>();
        
        try {
            // Construct the API URL
            String encodedQuery = EncodingUtil.urlEncode(searchQuery, 'UTF-8');
            String endpoint = 'https://ac.cnstrc.com/search/' + encodedQuery;
            
            // Create HTTP request
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');
            req.setTimeout(30000); // 30 seconds timeout
            
            // Add required parameters
            req.setHeader('Content-Type', 'application/json');
            
            // Add query parameters
            String queryParams = '?c=ciojs-client-2.66.0';
            queryParams += '&key=key_887ZYxRgkGOsRVKl';
            queryParams += '&i=ee57cd81-648c-4598-87d1-e0466d7d2c17';
            queryParams += '&s=2';
            queryParams += '&offset=0';
            queryParams += '&num_results_per_page=5'; // Limit to 5 records
            
            req.setEndpoint(endpoint + queryParams);
            
            // Make the HTTP call
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if (res.getStatusCode() == 200) {
                // Parse the JSON response
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                
                // Navigate to response -> results
                if (responseMap.containsKey('response')) {
                    Map<String, Object> responseSection = (Map<String, Object>) responseMap.get('response');
                    
                    if (responseSection.containsKey('results')) {
                        List<Object> results = (List<Object>) responseSection.get('results');
                        
                        // Process each result
                        for (Object resultObj : results) {
                            Map<String, Object> result = (Map<String, Object>) resultObj;
                            
                            if (result.containsKey('data')) {
                                Map<String, Object> data = (Map<String, Object>) result.get('data');
                                
                                ProductInfo product = new ProductInfo();
                                
                                // Extract product information
                             //   product.Id = (String) data.get('id');
                                product.Title = (String) data.get('title');
                                product.leaderSkuImage = (String) data.get('leaderSkuImage');
                                product.url = (String) data.get('url');
                             //   product.description = (String) data.get('description');
                              /*  
                                // Handle group_ids array
                                if (data.containsKey('group_ids') && data.get('group_ids') != null) {
                                    List<Object> groupIds = (List<Object>) data.get('group_ids');
                                    for (Object groupId : groupIds) {
                                        product.group_ids.add(String.valueOf(groupId));
                                    }
                                }
                                */
                                products.add(product);
                            }
                        }
                    }
                }
            } else {
                System.debug('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
                throw new CalloutException('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getStatus());
            }
            
        } catch (Exception e) {
            System.debug('Exception in searchProducts: ' + e.getMessage());
            throw e;
        }
        
        return products;
    }
    
    // Non-invocable method for direct testing
    public static List<ProductInfo> searchProductsDirect(String searchQuery) {
        return searchProducts(searchQuery);
    }
}