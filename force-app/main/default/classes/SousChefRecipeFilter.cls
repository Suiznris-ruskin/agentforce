public with sharing class SousChefRecipeFilter {
    //Invocable method takes a list of recommended recipes, and the full details, and filters them to return only the recommended recipes
    
    @InvocableMethod(label='Sous Chef Recipe Filter' description='Takes the recommended list of recipes and outputs filtered recipe JSON and recipe summaries')
    public static List<Response> filterRecipes(List<Request> inputList) {
        
        List<Response> responseList = new List<Response>();
        Response response = new Response();

        //Deserialize JSON Inputs to Apex
    //    RecommendedRecipes recommendedRecipes = (RecommendedRecipes)JSON.deserialize(inputList[0].recommendationJSON, RecommendedRecipes.class);       // RecipeDetailsList recipeDetailsList = inputList[0].recipeDetails;
        RecommendationPayload recommendedRecipes = (RecommendationPayload)JSON.deserialize(inputList[0].recommendationJSON, RecommendationPayload.class);
        RecipeDetailsList recipeDetails =  (RecipeDetailsList)JSON.deserialize(inputList[0].recipeDetailsJSON, RecipeDetailsList.class);
        RecipeSummaryList recipeSummaries = (RecipeSummaryList)JSON.deserialize(inputList[0].recipeSummaryJSON, RecipeSummaryList.class);

        RecipeDetailsList filteredRecipeDetailsList = new RecipeDetailsList();
        filteredRecipeDetailsList.recipes = new List<SousChefRecipeSearch.RecipeDetails> ();
        RecipeSummaryList filteredRecipeSummaryList = new RecipeSummaryList();
        filteredRecipeSummaryList.recipeSummaries = new List<SousChefRecipeSearch.RecipeSummary>();

        Map<String, SousChefRecipeSearch.RecipeDetails> recipeDetailsMap = new Map<String, SousChefRecipeSearch.RecipeDetails> ();
        Map<String, SousChefRecipeSearch.RecipeSummary> recipeSummaryMap = new Map<String, SousChefRecipeSearch.RecipeSummary> ();
        
        system.debug('recommendedRecipes1: ' + recommendedRecipes);
        system.debug('recipeDetailsList: ' + inputList[0].recipeDetailsJSON);
        system.debug('recipeSummaryList: ' + recipeSummaries);

        //Filter Apex Classes
        for (recommendedRecipe recipe : recommendedRecipes.recommendedRecipes) {
            System.debug('recipe: ' + recipe);
            for (SousChefRecipeSearch.RecipeDetails recipeDetail : recipeDetails.recipes) {
            if (recipeDetail.recipeId == recipe.recipeId) {
                recipeDetailsMap.put(recipeDetail.recipeId, recipeDetail);
                //filteredRecipeDetailsList.recipes.add(recipeDetail);
                system.debug('Match');
                  
                }
           }
            for (SousChefRecipeSearch.RecipeSummary recipeSummary : recipeSummaries.recipeSummaries) {
                if (recipe.recipeId == recipeSummary.recipeId) {
                    recipeSummaryMap.put(recipeSummary.recipeId, recipeSummary);
                  //  filteredRecipeSummaryList.recipeSummaries.add(recipeSummary);
                }
            }
        }
     //  Set<SousChefRecipeSearch.RecipeDetails> filteredDetailsSet = new Set<SousChefRecipeSearch.RecipeDetails> ();
     //   Set <SousChefRecipeSearch.RecipeSummary> filteredSummarySet = new Set<SousChefRecipeSearch.RecipeSummary> (filteredRecipeSummaryList.recipeSummaries);
        system.debug('Filtered Details: ' + recipeDetailsMap.values());
        system.debug('Filtered Summary: ' + recipeSummaryMap.values());
        RecipeDetailsList filteredRecommendedRecipes = new RecipeDetailsList();
        filteredRecommendedRecipes.recipes = recipeDetailsMap.values();
        response.filteredRecipeDetailsJSON = JSON.serialize(filteredRecommendedRecipes);
        response.filteredRecipeSummariesJSON = JSON.serialize(recipeSummaryMap.values());
        responseList.add(response);
        return responseList; 
    }
    
    public class Response {
        @InvocableVariable
        public String filteredRecipeSummariesJSON;
        @InvocableVariable
        public String filteredRecipeDetailsJSON;
      
    }
    public class Request {
        @InvocableVariable
        public String recommendationJSON;
        @InvocableVariable
        public String recipeDetailsJSON;
          @InvocableVariable
        public String recipeSummaryJSON;
        @InvocableVariable
        public List<SousChefRecipeSearch.RecipeSummary> recipeSummaries;
        @InvocableVariable
        public List<SousChefRecipeSearch.RecipeDetails> recipeDetails;

    }
    public class RecipeDetailsList {
        public List<SousChefRecipeSearch.RecipeDetails> recipes;
    }
    public class RecipeSummaryList {
        public List<SousChefRecipeSearch.RecipeSummary> recipeSummaries;
    }
    
// New Outer Wrapper to hold all the top-level JSON properties
public class RecommendationPayload {
    public String searchKeywords;
    public String conversationalResponse;
    public String recommendation;
    public String rational;
    // This property name MUST match the key in your JSON
    public List<recommendedRecipe> recommendedRecipes; 
}
// The inner recipe class remains the same
public class recommendedRecipe {
    public String recipeId;
    public String rational;
    public String rankOrder;
}

}