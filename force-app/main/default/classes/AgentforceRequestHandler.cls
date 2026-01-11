public class AgentforceRequestHandler {
    
    public static void getScheduleInfofromAgentForce() {
        
        Invocable.Action action = Invocable.Action.createCustomAction(
            'generateAiAgentResponse', 
            'EDL_Service_Agent'
        );
        
        action.setInvocationParameter(
            'userMessage', 
            'Get details on the Schedule of benefits which are available'
        );
        
        List < Invocable.Action.Result > actionResults = action.invoke();
        Invocable.Action.Result actionResult = actionResults[ 0 ];
        
        if ( actionResult.isSuccess() ) {
            
            System.debug( 
                'Session Id: ' + 
                actionResult.getOutputParameters().get( 'sessionId' ) 
            );
            System.debug( 
                'Agent Response: ' + 
                actionResult.getOutputParameters().get( 'agentResponse' ) 
            );
            
        } else {
            
            System.debug( actionResult.getErrors() );
            
        }
        
    }
    
}