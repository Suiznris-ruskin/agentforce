import {
    LightningElement,
    api
} from 'lwc';

export default class CustomCarouselCards extends LightningElement {
    @api records = []; // 👈 dynamic input list
    activeIndex = 0; // first slide active
    touchStartX = 0;
    touchEndX = 0;
    @api carddatatype;


    get showRecipes() {
        return this.carddatatype === 'recipes';
    }

    get slides() {
        if (!this.records || this.records.length === 0) return [];
        return this.records.map((r, i) => {
            const isActive = i === this.activeIndex;
            return {
                ...r,
                index: i,
                humanIndex: i + 1,
                panelId: `rc-panel-${i}`,
                indicatorId: `rc-indicator-${i}`,
                panelClass: `slds-carousel__panel ${isActive ? 'slds-show' : 'slds-hide'}`,
                indicatorClass: `slds-carousel__indicator ${isActive ? 'slds-is-active' : ''}`,
                buttonClass: `slds-carousel__indicator ${isActive ? 'slds-carousel__indicator-action slds-is-active' : 'slds-carousel__indicator-action'}`,
                ariaHidden: isActive ? 'false' : 'true',
                ariaSelected: isActive ? 'true' : 'false',
                tabIndex: isActive ? '0' : '-1'
            };
        });
    }

    goToSlide = (evt) => {
        this.activeIndex = Number(evt.currentTarget.dataset.index);
        // console.log('goToSlide--', this.activeIndex);
        // console.log('slides--', JSON.stringify(this.slides));
    };

    handleKeydown = (evt) => {
        if (evt.key === 'ArrowRight') {
            this.activeIndex = (this.activeIndex + 1) % this.records.length;
        }
        if (evt.key === 'ArrowLeft') {
            this.activeIndex = (this.activeIndex + this.records.length - 1) % this.records.length;
        }
    };

    // Swipe support
    handleTouchStart = (evt) => (this.touchStartX = evt.changedTouches[0].screenX);
    handleTouchEnd = (evt) => {
        this.touchEndX = evt.changedTouches[0].screenX;
        const diff = this.touchStartX - this.touchEndX;
        if (Math.abs(diff) > 50) {
            this.activeIndex =
                diff > 0 ?
                (this.activeIndex + 1) % this.records.length :
                (this.activeIndex + this.records.length - 1) % this.records.length;
        }
    };

    connectedCallback() {
        console.log('records--', JSON.stringify(this.records));
    }
}