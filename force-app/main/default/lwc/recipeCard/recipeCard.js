import { LightningElement } from 'lwc';

export default class RecipeCard extends LightningElement {
    recipe = {
        name: 'Creamy Garlic Pasta',
        imageUrl: 'https://assets.wsimgs.com/wsimgs/ab/images/dp/recipe/202531/0001/img102l.jpg',
        description: 'A rich and creamy pasta dish with roasted garlic and parmesan cheese.',
        rating: 4.8,
        cookingTime: '20 mins',
        difficulty: 'Easy',
        keyIngredients: ['Pasta', 'Garlic', 'Heavy cream', 'Parmesan'],
        totalIngredients: 7
    };

    get difficultyClass() {
        const baseClass = 'detail-text difficulty-';
        switch (this.recipe.difficulty.toLowerCase()) {
            case 'easy':
                return baseClass + 'easy';
            case 'medium':
                return baseClass + 'medium';
            case 'hard':
                return baseClass + 'hard';
            default:
                return baseClass + 'easy';
        }
    }

    get hasMoreIngredients() {
        return this.recipe.totalIngredients > this.recipe.keyIngredients.length;
    }

    get moreIngredientsCount() {
        return this.recipe.totalIngredients - this.recipe.keyIngredients.length;
    }
}