public with sharing class GenAiPlannerController {
    @InvocableMethod(label='Export GenAi Plans' description='Exports GenAi plans along with their scenarios and tasks.')
    public static List<String> exportGenAiPlans() {
        List<String> planIds = new List<String>();
        List<GenAiPlannerDefinition> plans = [SELECT DeveloperName,Description FROM GenAiPlannerDefinition limit 2];
        for (GenAiPlannerDefinition plan : plans) {
            planIds.add(
                    'Agent Description:"' + plan.Description + '" Agent Name:"' + plan.DeveloperName +'"');
        }
        system.debug(planIds);
        return planIds;
    }   
    
}