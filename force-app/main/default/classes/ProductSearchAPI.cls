public with sharing class ProductSearchAPI {
    
    // Input wrapper class for the invocable method
    public class SearchInput {
        @InvocableVariable(label='Search Query' description='The search term to query products' required=true)
        public String searchQuery='Lights';
    }
    
    // Output wrapper class for the invocable method
    public class SearchOutput {
        @InvocableVariable(label='Products' description='List of products found')
        public List<ProductRecord> products;
        
        @InvocableVariable(label='Success' description='Whether the API call was successful')
        public Boolean success;
        
        @InvocableVariable(label='Error Message' description='Error message if the call failed')
        public String errorMessage;
    }
    
    // Product record wrapper class
    public class ProductRecord {
        @InvocableVariable(label='Product ID' description='Product identifier')
        public String id;
        
        @InvocableVariable(label='Title' description='Product title')
        public String title;
        
        @InvocableVariable(label='Image URL' description='Product image URL')
        public String imageUrl;
        
        @InvocableVariable(label='Leader SKU' description='Product leader SKU')
        public String leaderSku;
        
        @InvocableVariable(label='Description' description='Product description')
        public String description;
        
  //      @InvocableVariable(label='Sale Price Max' description='Maximum sale price')
  //      public Decimal salePriceMax;
        
        @InvocableVariable(label='Group IDs' description='Product group identifiers')
        public List<String> groupIds;
    }
    
    // API response wrapper classes
    public class APIResponse {
        public List<ResultItem> results;
    }
    
    public class ResultItem {
        public DataItem data;
    }
    
    public class DataItem {
        public String id;
        public String title;
        public String image_url;
        public String leaderSku;
        public String description;
  //      public Decimal salePriceMax;
        public List<String> group_ids;
    }
    
    @InvocableMethod(label='Search Products' description='Search products using the external API')
    public static List<SearchOutput> SearchProducts(List<SearchInput> inputs) {
        List<SearchOutput> outputs = new List<SearchOutput>();
        
        for (SearchInput input : inputs) {
            SearchOutput output = new SearchOutput();
            output.products = new List<ProductRecord>();
            
            try {
                // Build the API URL
                String searchQuery = EncodingUtil.urlEncode(input.searchQuery, 'UTF-8');
                String apiUrl = 'https://ac.cnstrc.com/v1/search/' + searchQuery;
                
                // Add query parameters
                apiUrl += '?c=ciojs-client-2.66.0';
                apiUrl += '&key=key_887ZYxRgkGOsRVKl';
                apiUrl += '&i=ee57cd81-648c-4598-87d1-e0466d7d2c17';
                apiUrl += '&s=2';
                apiUrl += '&offset=0';
                apiUrl += '&num_results_per_page=5'; // Limit to 5 records as requested
                
                // Make the HTTP callout
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint(apiUrl);
                request.setMethod('GET');
                request.setTimeout(120000); // 2 minutes timeout
                
                HttpResponse response = http.send(request);
                
                if (response.getStatusCode() == 200) {
                    // Parse the JSON response
                    APIResponse apiResponse = (APIResponse) JSON.deserialize(response.getBody(), APIResponse.class);
                    
                    if (apiResponse.results != null) {
                        for (ResultItem result : apiResponse.results) {
                            if (result.data != null) {
                                ProductRecord product = new ProductRecord();
                                product.id = result.data.id;
                                product.title = result.data.title;
                                product.imageUrl = result.data.image_url;
                                product.leaderSku = result.data.leaderSku;
                                product.description = result.data.description;
 //                               product.salePriceMax = result.data.salePriceMax;
                                product.groupIds = result.data.group_ids;
                                
                                output.products.add(product);
                            }
                        }
                    }
                    
                    output.success = true;
                    output.errorMessage = '';
                } else {
                    output.success = false;
                    output.errorMessage = 'HTTP Error: ' + response.getStatusCode() + ' - ' + response.getStatus();
                }
                
            } catch (Exception e) {
                output.success = false;
                output.errorMessage = 'Exception: ' + e.getMessage();
            }
            
            outputs.add(output);
        }
        
        return outputs;
    }
}