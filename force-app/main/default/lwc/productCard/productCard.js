import { LightningElement, api } from 'lwc';

export default class ProductCard extends LightningElement {
    // Content (all  so a parent can pass values)
    @api productData;

    productTitle ; //'Heavy-Bottom Risotto Pan';
    productPrice;//'$49.99';
    productDescription;//'Perfect heat distribution for creamy risotto';
    productRating;//'4.8';

    // Media & CTA
    productImage ;//'https://images.unsplash.com/photo-1598683387046-f31bf43a0dc7?q=80';
    imageAlt;//'Pan with lid on a stove';

    ctaLabel;
    ctaIconName;
    ctaUrl;        // optional - if set, opens in new tab
    ctaTarget = '_blank';
     
    connectedCallback(){
        this.productTitle = this.productData.productTitle; //'Heavy-Bottom Risotto Pan';
        this.productPrice = this.productData.productPrice;//'$49.99';
        this.productDescription = this.productData.productDescription;//'Perfect heat distribution for creamy risotto';
        this.productRating = this.productData.productRating;//'4.8';

        // Media & CTA
        this.productImage =
            this.productData.productImage;//'https://images.unsplash.com/photo-1598683387046-f31bf43a0dc7?q=80';
        this.imageAlt = this.productData.productTitle;//'Pan with lid on a stove';
        this.ctaLabel = 'Check the Product';
        this.ctaIconName = 'utility:new_window';

        this.ctaUrl;        // optional - if set, opens in new tab
        this.ctaTarget = '_blank';
    }

    handleCtaClick() {
        if (this.ctaUrl) {
            window.open(this.ctaUrl, this.ctaTarget);
        } else {
            this.dispatchEvent(new CustomEvent('cta', {
                detail: {
                    title: this.productTitle,
                    price: this.productPrice,
                    rating: this.productRating
                }
            }));
        }
    }
}