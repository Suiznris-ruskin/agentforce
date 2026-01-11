/**
 * @description
 * LWC component to display a recipe card overview.
 * Clicking the card opens the recipe URL in a new browser tab.
 *
 * Author: Palash Dubey
 */
import { LightningElement, api } from 'lwc';

export default class RecipeCardOverview extends LightningElement {
    /** Recipe object expected to have a recipeURL property */
    @api recipe;

    /**
     * Opens the recipe URL in a new tab when the card is clicked.
     */
    handleClick() {
        window.open(this.recipe?.recipeURL, '_blank');
    }

    /**Show servings only when the data is present else, dont show on the card */
    get showServings(){
          return !(this.recipe?.servings == 0 || this.recipe?.servings === null || this.recipe?.servings === undefined || this.recipe?.servings === '');
    }
}