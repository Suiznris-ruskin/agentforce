/**
 * @description A simple Apex class to make an API call to a product search endpoint
 * and log the full JSON response in the debug logs.
 */
public with sharing class SimpleProductSearchLogger {

    // Base URL for the external product search API.
    private static final String API_BASE_URL = 'https://ac.cnstrc.com/search/';
    // API Key for authentication.
    // Replace with your actual key or retrieve from Custom Metadata/Setting in production.
    private static final String C_Value = 'c=ciojs-client-2.66.0';
    private static final String API_KEY = 'key_887ZYxRgjGOsRVKl';

    // Other fixed query parameters for the API call.
    private static final String API_PARAMS = '&i=ee57cd81-648c-4598-87d1-e0466d7d2c17&s=2&offset=0&num_results_per_page=10';

    /**
     * @description Makes an API call to the product search endpoint and logs the full response.
     * @param searchQuery The string to search for in the product catalog.
     */
    public static void logProductSearchResponse(String searchQuery) {
        if (String.isBlank(searchQuery)) {
            System.debug(LoggingLevel.WARN, 'Search query is empty. No API call will be made.');
            return;
        }

        // Construct the full API URL
        // It's good practice to URL-encode the search query to handle special characters.
        String fullUrl = API_BASE_URL + EncodingUtil.urlEncode(searchQuery, 'UTF-8') + 'c=' + C_Value +
                         '&key=' + API_KEY + API_PARAMS;

        HttpRequest req = new HttpRequest();
        req.setEndpoint(fullUrl);
        req.setMethod('GET');
        req.setTimeout(60000); // Set timeout to 60 seconds (optional, default is 10s)

        Http http = new Http();
        HttpResponse res;

        System.debug(LoggingLevel.INFO, 'Attempting API call to: ' + fullUrl);

        try {
            res = http.send(req);

            // Check for successful response status code
            if (res.getStatusCode() == 200) {
                System.debug(LoggingLevel.INFO, 'API Call Successful. Response Body:');
                System.debug(LoggingLevel.INFO, res.getBody()); // Log the entire response body
            } else {
                System.debug(LoggingLevel.ERROR, 'API Call Failed. Status Code: ' + res.getStatusCode() + ', Status: ' + res.getStatus());
                System.debug(LoggingLevel.ERROR, 'Response Body: ' + res.getBody()); // Log error response body
            }
        } catch (System.CalloutException e) {
            // Catch specific callout exceptions (e.g., network issues, endpoint not found)
            System.debug(LoggingLevel.ERROR, 'Callout Exception occurred: ' + e.getMessage());
        } catch (Exception e) {
            // Catch any other unexpected exceptions
            System.debug(LoggingLevel.ERROR, 'An unexpected error occurred: ' + e.getMessage());
        }
    }

    // Example of how to call this method (e.g., from Anonymous Apex or another class)
    
    public static void exampleUsage() {
        logProductSearchResponse('lighs');
     //   logProductSearchResponse('chairs');
     //   logProductSearchResponse(''); // Test with empty query
    }
    
}