/**
 * @description
 * LWC component to parse and display a carousel of recipe cards.
 * Parses JSON input string with enhanced cleaning and fallback logic.
 * Normalizes time-related fields and appends URL parameters from a custom label.
 * Handles recipe selection events.
 * 
 * Author: Palash Dubey
 */
import { LightningElement, api, track } from 'lwc';
//import sousChefRecipeParam from "@salesforce/label/c.SousChefRecipeURLParams";
import { replaceDoubleQuotes,parseMaybeDoubleEncoded } from 'c/jsonUtils'; //cleanJSONString, safeParseJSON,

export default class RecipeCarouselCards extends LightningElement {
    @api value; // Input object containing recipeDataJSON string
    recipesList = []; // Parsed list of recipes
    successMessage = '';
    errorMessage = '';
    recommendation = '';

    @track conversationalResponse = '';
    @track selectedRecipeName;

    defaultImageUrl = "https://images.unsplash.com/photo-1612178537253-bccd437b730e?q=80&w=2574";

    customLabels = {
   //     sousChefRecipeParam
    };

    /**
     * Lifecycle hook called when component is inserted into the DOM.
     * Parses recipe data from JSON string with enhanced cleaning and fallback.
     * Normalizes time fields and appends URL parameters.
     */
    connectedCallback() {
        try {
            let recipesJSONData = parseMaybeDoubleEncoded(
                replaceDoubleQuotes(
                    this.value.cardDataJSON.replace(/\u00A0/g, ' ')
                )
            );

            // console.log('recipesJSONData--',JSON.stringify(recipesJSONData))

            if (recipesJSONData) {
                if (recipesJSONData.recipes && Array.isArray(recipesJSONData.recipes)) {
                    this.recipesList = recipesJSONData.recipes;
                } else if (Array.isArray(recipesJSONData)) {
                    this.recipesList = recipesJSONData;
                } else {
                    console.error('Unexpected data structure:', recipesJSONData);
                    this.recipesList = [];
                }
            } else {
                this.recipesList = [];
            }

            if (this.recipesList) {
                this.recipesList.forEach(recipe => {
                    ['prepTime', 'cookTime', 'servings'].forEach(key => {
                        const rawValue = recipe[key];
                        // Skip processing if value is null, undefined, or empty string
                        if (rawValue == null || rawValue === '') {
                            recipe[key] = '';
                            return;
                        }
                        const normalized = this.normalizeTime(rawValue);
                        recipe[key] = (normalized === 'NaN' || !normalized) ? '' : normalized;
                    });

                    // Add the params at the end of Recipe URL
                    recipe.recipeURL = recipe?.recipeURL //+ this.customLabels?.sousChefRecipeParam;
                    recipe.servings = this.isValidServing(recipe?.servings) ? recipe.servings :
                        this.isValidServing(recipe?.servingsMax) ? recipe.servingsMax :
                        this.isValidServing(recipe?.servingsMin) ? recipe.servingsMin :
                        '';


                });
            }
        } catch (error) {
            console.error('An error occurred:', JSON.stringify(error.message));
        }
    }

    /**
     * Normalizes time values by converting them to integers and strings.
     * @param {string|number} value - The raw time value to normalize.
     * @returns {string} - Normalized time as string or empty string if invalid.
     */
    normalizeTime(value) {
        let num = Math.floor(parseFloat(value));
        return num.toString();
    }

    isValidServing(value) {
        if (value === null || value === undefined) return false;
        const num = Number(value);
        return !isNaN(num) && num > 0;
    }


}