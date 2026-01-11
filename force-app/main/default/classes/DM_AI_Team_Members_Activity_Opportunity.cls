public class DM_AI_Team_Members_Activity_Opportunity {
    public class Request {
        @InvocableVariable(required=true)
        public String TeamMembers;
    }
    
    public class Response {
        @InvocableVariable(required=true)
        public String Prompt;  
    }
   
    @InvocableMethod(label='DM AI Team Members Activity Opportunity Prompt'
                     description='Summarizes team member activities for opportunities'
    )
    public static List<Response> summarize(List<Request> requests) {
        List<Response> responseList = new List<Response>();
        
        Request request = requests[0];  // Only one element is passed
        Response finalResponse = new Response();
        
        // Split the comma-separated string into a list
        List<String> teamMembersList = new List<String>();
        if (String.isNotBlank(request.TeamMembers)) {
            String[] tempList = request.TeamMembers.split(',');
            for (String member : tempList) {
                // Trim whitespace and add to list if not empty
                String trimmedMember = member.trim();
                if (String.isNotBlank(trimmedMember)) {
                    teamMembersList.add(trimmedMember);
                }
            }
        }
        
        // Build the summary
        String summary = '';
        if (!teamMembersList.isEmpty()) {
            if (teamMembersList.size() == 1) {
                summary = 'Team member ' + teamMembersList[0] + ' is working on this opportunity.';
            } else {
                summary = 'Team members ';
                for (Integer i = 0; i < teamMembersList.size(); i++) {
                    if (i == teamMembersList.size() - 1) {
                        // Last member - use "and"
                        summary += 'and ' + teamMembersList[i];
                    } else if (i == teamMembersList.size() - 2) {
                        // Second to last member - no comma before "and"
                        summary += teamMembersList[i] + ' ';
                    } else {
                        // All other members - add comma
                        summary += teamMembersList[i] + ', ';
                    }
                }
                summary += ' are working on this opportunity.';
            }
        } else {
            summary = 'No team members specified for this opportunity.';
        }
        
        finalResponse.Prompt = summary;
        responseList.add(finalResponse);
        return responseList;
    }    
}