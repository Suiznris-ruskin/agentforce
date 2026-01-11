/* Class Name		:	WilliamSonomaConfigRetrieverHelper
* Author			:	SFDC
* Date				:	18-Sep-2025
* Description		:	Helper class to manage Data Cloud Retriever configuration from Custom Metadata
*
* Modification Log	:
* Date			|	Author	|	Description
*
*/

public class WilliamSonomaConfigRetrieverHelper {
    
    // Cache to store metadata to avoid repeated queries
    private static Map<String, William_Sonoma_DMO_Search_Configuration__mdt> configCache = new Map<String, William_Sonoma_DMO_Search_Configuration__mdt>();
    
    /**
     * @Method Name    : getRetrieverConfig
     * @description    : Get retriever configuration from custom metadata
     * @param          : String configName - Developer name of the custom metadata record
     * @return         : RetrieverConfig - Configuration wrapper with all values
     */
    public static RetrieverConfig getRetrieverConfig(String configName) {
        return getRetrieverConfig(configName, getDefaultConfig());
    }
    
    /**
     * @Method Name    : getRetrieverConfig
     * @description    : Get retriever configuration from custom metadata with custom fallback
     * @param          : String configName - Developer name of the custom metadata record
     * @param          : RetrieverConfig fallbackConfig - Custom fallback configuration
     * @return         : RetrieverConfig - Configuration wrapper with all values
     */
    public static RetrieverConfig getRetrieverConfig(String configName, RetrieverConfig fallbackConfig) {
        try {
            // Check cache first
            William_Sonoma_DMO_Search_Configuration__mdt config = configCache.get(configName);
            
            if (config == null) {
                // Query metadata if not in cache
                List<William_Sonoma_DMO_Search_Configuration__mdt> configs = [
                    SELECT Index_DMO__c, Chunk_DMO__c, Transformed_DMO__c, 
                           Search_Index__c, Search_Type__c, Record_Limit__c, 
                           Language__c
                    FROM William_Sonoma_DMO_Search_Configuration__mdt 
                    WHERE DeveloperName = :configName 
                    LIMIT 1
                ];
                
                if (!configs.isEmpty()) {
                    config = configs[0];
                    configCache.put(configName, config);
                }
            }
            
            // If metadata found, use it; otherwise use fallback
            if (config != null) {
                return new RetrieverConfig(
                    config.Index_DMO__c,
                    config.Chunk_DMO__c,
                    config.Transformed_DMO__c,
                    String.isNotBlank(config.Search_Index__c) ? config.Search_Index__c : fallbackConfig.searchIndex,
                    String.isNotBlank(config.Search_Type__c) ? config.Search_Type__c : fallbackConfig.searchType,
                    config.Record_Limit__c != null ? Integer.valueOf(config.Record_Limit__c) : fallbackConfig.recordLimit,
                    String.isNotBlank(config.Language__c) ? config.Language__c : fallbackConfig.language
                );
            } else {
                // Return fallback if no metadata found
                return fallbackConfig;
            }
            
        } catch (Exception ex) {
            // Log error and return fallback configuration
            System.debug('Error retrieving Data Cloud Retriever Config: ' + ex.getMessage());
            return fallbackConfig;
        }
    }
    
    /**
     * @Method Name    : getDefaultConfig
     * @description    : Get default configuration values
     * @return         : RetrieverConfig - Default configuration
     */
    private static RetrieverConfig getDefaultConfig() {
        return new RetrieverConfig(
            'default_index__dlm',
            'default_chunk__dlm', 
            'default_transformed__dlm',
            'Hybrid',
            'hybrid_search',
            50,
            'en_US'
        );
    }
    
    /**
     * @Class Name     : RetrieverConfig
     * @description    : Wrapper class to hold retriever configuration values
     */
    public class RetrieverConfig {
        public String indexDMO;
        public String chunkDMO;
        public String transformedDMO;
        public String searchIndex;
        public String searchType;
        public Integer recordLimit;
        public String language;
        
        public RetrieverConfig(String indexDMO, String chunkDMO, String transformedDMO, 
                              String searchIndex, String searchType, Integer recordLimit, String language) {
            this.indexDMO = indexDMO;
            this.chunkDMO = chunkDMO;
            this.transformedDMO = transformedDMO;
            this.searchIndex = searchIndex;
            this.searchType = searchType;
            this.recordLimit = recordLimit;
            this.language = language;
        }
    }
}