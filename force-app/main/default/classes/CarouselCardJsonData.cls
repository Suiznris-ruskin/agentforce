@JsonAccess(serializable='always' deserializable='always')
global class CarouselCardJsonData {

    @AuraEnabled
    global String cardDataJSON;

    global CarouselCardJsonData(
        String cardDataJSON
    ) {
        this.cardDataJSON = cardDataJSON;
    }
    global CarouselCardJsonData(
    ) {
    }
}