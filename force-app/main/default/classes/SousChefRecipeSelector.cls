public with sharing class SousChefRecipeSelector {
    
    
    public class Request {
        @InvocableVariable
        public String recipeDetailsJSON;
    }
    public class Response {
        @InvocableVariable
        public String topFiveRecipeSummariesJSON;
        @InvocableVariable
        public String topFiveRecipeDetailsJSON;
    }
    public class RecipeDetailsList {
        public List<SousChefRecipeSearch.RecipeDetails> recipes;
    }
    public class RecipeSummaryList {
        public List<SousChefRecipeSearch.RecipeSummary> recipeSummaries;
    }
    
    @InvocableMethod(label='Sous Chef Recipe Selector' description='Takes the list of recipes returns the  top 5 unique recipes by score')
    public static List<Response> selectRecipes(List<Request> inputList) {
        
        RecipeDetailsList inputRecipeDetails = (RecipeDetailsList) JSON.deserialize(inputList[0].recipeDetailsJSON, RecipeDetailsList.class);
        
        System.debug('Selecting Top Unique Recipes');
        System.debug('Number of Recipes Input: ' + inputRecipeDetails.recipes.size());
        
        Map<String, SousChefRecipeSearch.RecipeDetails> recipeScoreMap = new Map<String, SousChefRecipeSearch.RecipeDetails> ();
        
        //Step 1: Get the highest score for each recipe ID 
        for(SousChefRecipeSearch.RecipeDetails recipeDetail : inputRecipeDetails.recipes) {
            //Loop through the records.  Add high scores for each recipe ID to the map
            if (recipeDetail.score != null && recipeDetail.score != null) {
                if (recipeScoreMap.containsKey(recipeDetail.recipeId)){
                    Decimal currentScore = recipeScoreMap.get(recipeDetail.recipeId).score ??0;
                    if (currentScore>recipeDetail.score){
                        recipeScoreMap.put(recipeDetail.recipeId, recipeDetail);
                    }
                }
                else{
                    recipeScoreMap.put(recipeDetail.recipeId, recipeDetail);
                }
            }
        }
        system.debug('Number of Unique Recipe Ids: ' + recipeScoreMap.size());

        //Step 2: Get a sorted list of scores
        List<ScoreSorter> scoreSorterList = new List<ScoreSorter>();
        for (String recipeId : recipeScoreMap.keySet()) {
            scoreSorterList.add(new ScoreSorter(recipeId, recipeScoreMap.get(recipeId).score));
        }
        scoreSorterList.sort();
        system.debug(scoreSorterList);

        //Step 3: Output the top 5 recipes
        RecipeDetailsList topFiveRecipeDetails =  new RecipeDetailsList();
        topFiveRecipeDetails.recipes = new List<SousChefRecipeSearch.RecipeDetails>();
        RecipeSummaryList topFiveRecipeSummaries = new RecipeSummaryList();
        topFiveRecipeSummaries.recipeSummaries = new List<SousChefRecipeSearch.RecipeSummary>();

        for(Integer i=0; i<5 && i< scoreSorterList.size(); i++){
            topFiveRecipeDetails.recipes.add(recipeScoreMap.get(scoreSorterList[i].recipeName));

            SousChefRecipeSearch.RecipeSummary recipeSummary = new SousChefRecipeSearch.RecipeSummary();
            recipeSummary.recipeId = scoreSorterList[i].recipeName;
            recipeSummary.description = recipeScoreMap.get(scoreSorterList[i].recipeName).description;
            recipeSummary.score = recipeScoreMap.get(scoreSorterList[i].recipeName).score;
            topFiveRecipeSummaries.recipeSummaries.add(recipeSummary);
        }
        system.debug('Top 5 Recipes: ' + topFiveRecipeDetails);
        system.debug('Top 5 Recipe Summaries: ' + topFiveRecipeSummaries);
        //Step 4: Serialize the output 
        Response response = new Response();
        response.topFiveRecipeDetailsJSON = JSON.serialize(topFiveRecipeDetails);
        response.topFiveRecipeSummariesJSON = JSON.serialize(topFiveRecipeSummaries);

        List<Response> responseList = new List<Response>();
        responseList.add(response);
        return responseList;
    } 
    public class ScoreSorter implements Comparable {
        public String recipeName {get; set;}
        public Decimal score {get; set;}
        
        public ScoreSorter(String name, Decimal score) {
            this.recipeName = name;
            this.score = score;
        }
        public Integer compareTo(Object compareTo) {
            Decimal otherScore = ((ScoreSorter)compareTo).score;
            if (this.score > otherScore) {
                return -1;
            } // Keep this one firsrt
            else if (this.score < otherScore) {
                return 1;
            } // this one down
            else {
                return 0;
            }
            
        }
    }
}
    
    //Recipe Summaries JSON { "score": 0.5614231824874878, "recipeId": "snapper-fish-tacos",  "description": "Don’t worry if the fillets break during grilling; they will be flaked into smaller pieces before serving. If this occurs, transfer them to a sheet of heavy-duty foil and finish grilling over a less hot part of the grill."}
    /*Recipe Details JSON: {
    "title": "Fish Tacos with Slaw",
    "servingsMin": 0,
    "servingsMax": 0,
    "servings": "0",
    "score": 0.7810593247413635,
    "recipeURL": "https://www.williams-sonoma.com/recipe/fish-tacos-with-slaw.html",
    "recipeId": "fish-tacos-with-slaw",
    "prepTime": "0",
    "ingredients": "1 cup finely shredded red cabbage&nbsp;\\n4 cups finely shredded green cabbage&nbsp;\\n3 Tbs. chopped fresh cilantro&nbsp;&nbsp;\\n1/4 cup chopped green onions\\n2 Tbs. fresh lime juice&nbsp;\\n1/2 tsp. sugar&nbsp;&nbsp;\\n1/2 tsp. kosher salt, plus more, to taste\\n1/8 tsp. cayenne pepper, plus more, to taste\\n&nbsp;&nbsp;\\nCanola oil for brushing\\n1 lb. firm white fish fillets such as cod, snapper or mahi mahi&nbsp;\\nKosher salt and freshly ground pepper, to taste&nbsp;\\n12 corn tortillas&nbsp;\\nLime wedges\\nSour cream\\nCilantro sprigs\\nHot sauce",
    "imageUrl": "https://assets.wsimgs.com/wsimgs/rk/images/dp/recipe/202508/0006/img98l.jpg",
    "description": "These light and delicious tacos are low in fat. Assemble them yourself, or let diners create their own.",
    "cookTime": "0"
    }*/