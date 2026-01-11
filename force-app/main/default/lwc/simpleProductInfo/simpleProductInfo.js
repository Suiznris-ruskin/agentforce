import { LightningElement } from 'lwc';

export default class SimpleProductInfo extends LightningElement {
    carouselItems = [
        {
            id: '1',
            src: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&h=600&fit=crop',
            header: 'Mountain Landscape',
            description: 'Beautiful mountain scenery with crystal clear lakes and majestic peaks reaching toward the sky.',
            alternativeText: 'Mountain landscape with lake',
            href: '#'
        },
        {
            id: '2',
            src: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800&h=600&fit=crop',
            header: 'Forest Trail',
            description: 'A peaceful forest trail winding through tall trees, perfect for hiking and nature exploration.',
            alternativeText: 'Forest trail with tall trees',
            href: '#'
        },
        {
            id: '3',
            src: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&h=600&fit=crop',
            header: 'Ocean Sunset',
            description: 'Stunning ocean sunset with golden hues reflecting on the water and gentle waves lapping the shore.',
            alternativeText: 'Ocean sunset with golden reflections',
            href: '#'
        },
        {
            id: '4',
            src: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&h=600&fit=crop',
            header: 'Desert Dunes',
            description: 'Vast desert landscape with rolling sand dunes shaped by wind and time under an endless sky.',
            alternativeText: 'Desert sand dunes landscape',
            href: '#'
        }
    ];
}