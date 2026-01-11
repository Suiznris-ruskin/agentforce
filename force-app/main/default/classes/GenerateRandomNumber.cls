public with sharing class GenerateRandomNumber {

    @InvocableMethod(label='Generate Random Number' description='Generates a random 6-digit number.')
    public static List<String> generateRandomNumber(List<String> inputs) {
        List<String> randomNumbers = new List<String>();

        for (String input : inputs) {
            // Generate a random 6-digit number
            Integer randomNumber = (Integer) (Math.random() * 900000) + 100000;
            randomNumbers.add(String.valueOf(randomNumber));
        }

        return randomNumbers;
    }
}